# webview_win_floating 3.0.4, patched

Copy of https://github.com/jakky1/webview_win_floating (BSD-3-Clause, see
LICENSE) without the Linux part, example and tests. Changes:

1. `runJavascript`: a failed call used an already moved `result` and crashed
   the app when the WebView2 process was gone; a failed script passed a null
   string on. Both now come back as an error or `null`.
2. `clearCache` removes the browsing history and the disk cache only;
   `clearLocalStorage` removes everything, cookies included. Both answer when
   WebView2 has finished.
3. Pages may not open new windows: such requests are dropped.
