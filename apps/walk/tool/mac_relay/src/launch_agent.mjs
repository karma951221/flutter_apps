// 로그인할 때 켜지고 죽으면 다시 켜지는 launchd 설정.
export const LABEL = 'com.lifelog.mac-relay';

const escape = (text) => text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
const string = (text) => `<string>${escape(text)}</string>`;

/** caffeinate -s: 전원이 연결된 동안 저절로 잠들지 않게 한다(배터리 · 덮개 닫힘은 막지 않는다). */
export const launchAgentPlist = ({ nodePath, script, logFile, path }) => `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key>${string(LABEL)}
<key>ProgramArguments</key><array>${['/usr/bin/caffeinate', '-s', nodePath, script, 'run'].map(string).join('')}</array>
<key>EnvironmentVariables</key><dict><key>PATH</key>${string(path)}</dict>
<key>RunAtLoad</key><true/>
<key>KeepAlive</key><true/>
<key>ThrottleInterval</key><integer>30</integer>
<key>StandardOutPath</key>${string(logFile)}
<key>StandardErrorPath</key>${string(logFile)}
</dict></plist>
`;
