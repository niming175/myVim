const fs = require('node:fs');
const { commands, extensions, window, workspace } = require('coc.nvim');

function saveWords(filename, words) {
  // 先独占临时文件，避免两个 Neovim 实例同时覆盖词库。
  const temporary = filename + '.tmp';
  const fd = fs.openSync(temporary, 'wx');
  try {
    const settings = fs.existsSync(filename)
      ? JSON.parse(fs.readFileSync(filename, 'utf8'))
      : {};
    const existing = settings?.userWords ?? [];
    if (!settings || typeof settings !== 'object' || Array.isArray(settings) || !Array.isArray(existing)) {
      throw new Error('无效的词库格式：' + filename);
    }
    settings.userWords = [...new Set([...existing, ...words])].sort();
    fs.writeFileSync(fd, JSON.stringify(settings, null, 2) + '\n');
    fs.renameSync(temporary, filename);
  } catch (error) {
    fs.rmSync(temporary, { force: true });
    throw error;
  } finally {
    fs.closeSync(fd);
  }
}

exports.activate = ({ asAbsolutePath, subscriptions }) => {
  const filename = asAbsolutePath('../cspell.user-words.json');
  const extensionId = 'coc-spell-checker';

  function register(extension) {
    if (extension.id !== extensionId) return;
    const client = extension.exports.cSpellClient();
    async function addWords(words) {
      if (!words.length) return;
      saveWords(filename, words);
      await client.triggerSettingsRefresh();
    }

    // 等拼写扩展注册完成，再接管命令和诊断菜单使用的加词入口。
    subscriptions.push(
      commands.registerCommand('cSpell.addWordToUserDictionarySilent',
        (word) => addWords(word.trim().split(/\s+/).filter(Boolean)), undefined, true),
      commands.registerCommand('cSpell.addWordToUserDictionary', async (word) => {
        const input = word ?? await window.requestInput(
          'Add Word to User Dictionary', await workspace.nvim.call('expand', ['<cword>']),
        );
        if (!input?.trim()) return;
        const { words } = await client.splitTextIntoDictionaryWords(input);
        await addWords(words);
      }),
    );
  }

  subscriptions.push(extensions.onDidActiveExtension(register));
  const extension = extensions.getExtensionById(extensionId);
  if (extension?.isActive) register(extension);
};
