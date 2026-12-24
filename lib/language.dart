import 'package:flutter/widgets.dart';

import 'server/controller.dart';

// The order matches the language indices saved by earlier releases.
enum Language {
  english('English', Locale('en', 'US')),
  simplified('简体中文', Locale('zh', 'CN')),
  traditional('繁體中文', Locale('zh', 'TW'));

  const Language(this.label, this.locale);
  final String label;
  final Locale locale;

  static Language resolve(Locale locale, [int? saved]) {
    if (saved != null && saved >= 0 && saved < values.length) {
      return values[saved];
    }
    if (locale.languageCode != 'zh') return english;
    return locale.scriptCode == 'Hant' ||
            const {'TW', 'HK', 'MO'}.contains(locale.countryCode)
        ? traditional
        : simplified;
  }

  static Language of(BuildContext context) =>
      resolve(Localizations.localeOf(context));

  String _t(String en, String cn, String tw) => switch (this) {
        english => en,
        simplified => cn,
        traditional => tw,
      };

  String get about => _t('About', '关于', '關於');
  String get language => _t('Language', '语言', '語言');
  String status(ServerPhase phase) => switch (phase) {
        ServerPhase.stopped => _t('Server is offline', '服务尚未启动', '服務尚未啟動'),
        ServerPhase.starting => _t('Starting server…', '正在启动服务…', '正在啟動服務…'),
        ServerPhase.running => _t('Server is running', '服务运行中', '服務執行中'),
        ServerPhase.stopping => _t('Stopping server…', '正在停止服务…', '正在停止服務…'),
      };
  String get address => _t('Network address', '网络地址', '網路位址');
  String get copyAddress => _t('Copy address', '复制地址', '複製位址');
  String get copied =>
      _t('WebDAV URL copied', '已复制 WebDAV 地址', '已複製 WebDAV 位址');
  String get start => _t('Start server', '启动服务', '啟動服務');
  String get stop => _t('Stop server', '停止服务', '停止服務');
  String get settings => _t('Server settings', '服务器配置', '伺服器設定');
  String get directory => _t('Shared folder', '分享路径', '分享路徑');
  String get choose =>
      _t('Select a folder to share', '请选择要分享的文件夹', '請選擇要分享的資料夾');
  String get browse => _t('Browse', '选择', '選擇');
  String get port => _t('Port', '端口', '連接埠');
  String get access => _t('Permissions', '访问权限', '存取權限');
  String get anonymous => _t('Anonymous', '匿名访问', '匿名存取');
  String get account => _t('Sign-in required', '账号登录', '帳號登入');
  String get addUser => _t('Add user', '添加用户', '新增使用者');
  String get removeUser => _t('Remove user', '删除用户', '移除使用者');
  String get duplicateUser => _t('Duplicate name', '用户名重复', '使用者名稱重複');
  String get missingPasswords =>
      _t('Enter passwords to start', '请先填写用户密码', '請先填寫使用者密碼');
  String userCount(int count) =>
      _t(count == 1 ? '1 user' : '$count users', '$count 个用户', '$count 位使用者');
  String permissions(int readers, int writers) => _t(
      '$readers read-only · $writers read & write',
      '$readers 个只读 · $writers 个读写',
      '$readers 位唯讀 · $writers 位讀寫');
  String get readOnly => _t('Read-only', '只读', '唯讀');
  String get fullAccess => _t('Read & write', '读写', '讀寫');
  String get publicWrite =>
      _t('Anyone can read and write', '同一网络中的任何人均可读写', '同一網路中的任何人均可讀寫');
  String get publicRead =>
      _t('Anyone can view and download', '无需登录，仅可浏览和下载', '免登入，僅可瀏覽和下載');
  String get readHint =>
      _t('Allow viewing and downloads only', '只允许浏览和下载文件', '只允許瀏覽和下載檔案');
  String get writeHint =>
      _t('Allow uploads, edits and deletions', '允许上传、修改和删除文件', '允許上傳、修改和刪除檔案');
  String get username => _t('Username', '用户名', '使用者名稱');
  String get password => _t('Password', '密码', '密碼');
  String get passwordHint => _t('Passwords are kept for this session only.',
      '密码仅在本次使用期间保留。', '密碼僅在本次使用期間保留。');
  String get showPassword => _t('Show password', '显示密码', '顯示密碼');
  String get hidePassword => _t('Hide password', '隐藏密码', '隱藏密碼');
  String get invalidUser => _t('Enter a username without a colon.',
      '请填写用户名，不能包含英文冒号。', '請填寫使用者名稱，不能包含英文冒號。');
  String get invalidPassword => _t('Enter a password.', '请填写密码。', '請填寫密碼。');
  String get cancel => _t('Cancel', '取消', '取消');
  String get save => _t('Save', '保存', '儲存');
  String get ok => _t('OK', '知道了', '知道了');
  String get footer => _t(
      'Devices on the same network can connect at the address above.',
      '同一网络中的设备可通过上方地址连接。',
      '同一網路中的裝置可透過上方位址連線。');
  String get localOnly => _t(
      'No LAN address found. This address works on this device only.',
      '未找到局域网地址，当前地址仅可在本机使用。',
      '找不到區域網路位址，目前的位址僅可在本機使用。');
  String get badPort => _t('Enter a port from 1 to 65535.',
      '端口号应在 1 到 65535 之间。', '連接埠應在 1 到 65535 之間。');
  String get portInUse => _t('This port is in use. Choose another port.',
      '端口已被占用，请更换端口。', '連接埠已被占用，請更換連接埠。');
  String get folderError => _t('Cannot access the folder. Select it again.',
      '无法访问分享文件夹，请重新选择。', '無法存取分享資料夾，請重新選擇。');
  String get error => _t('Operation failed', '操作失败', '操作失敗');
  String get quit => _t('Stop and quit', '停止并退出', '停止並結束');
  String get quitHint => _t('Quitting will disconnect all clients.',
      '退出后，所有设备与服务的连接都将断开。', '結束後，所有裝置與服務的連線都將中斷。');
}
