// Google Apps Script — MBER Opener
// Deploy this at script.google.com as a Web App with access set to "Anyone"
// No changes needed to this file — all configuration is handled in mber_config.txt

function doGet(e) {
  if (!e.parameter.path) {
    return HtmlService.createHtmlOutput(`
      <html>
        <body style="font-family: Arial, sans-serif; padding: 24px; max-width: 600px;">
          <h2>MBER Link Builder</h2>
          <p>Paste a Windows path below to generate a Calendar-ready link.</p>
          <textarea id="pathInput" rows="3" style="width:100%; font-size:14px; padding:8px;"
            placeholder="\\\\YOUR_SERVER_NAME\\path\\to\\folder"></textarea>
          <br><br>
          <button onclick="generate()" style="font-size:16px; padding:8px 16px;">Generate Link</button>
          <br><br>
          <div id="result" style="display:none;">
            <strong>Your Calendar link:</strong><br><br>
            <input id="linkBox" type="text" style="width:100%; font-size:12px; padding:8px;" readonly/>
            <br><br>
            <button onclick="copyLink()" style="font-size:14px; padding:6px 12px;">Copy to clipboard</button>
            <span id="copied" style="margin-left:10px; color:green; display:none;">Copied!</span>
            <br><br>
            <a id="testLink" href="#" style="font-size:16px;">Test link</a>
          </div>
          <script>
            const base = "${ScriptApp.getService().getUrl()}";
            function generate() {
              const path = document.getElementById("pathInput").value.trim();
              if (!path) { alert("Please enter a path."); return; }
              const encoded = encodeURIComponent(path);
              const full = base + "?path=" + encoded;
              document.getElementById("linkBox").value = full;
              document.getElementById("testLink").href = full;
              document.getElementById("result").style.display = "block";
            }
            function copyLink() {
              const box = document.getElementById("linkBox");
              box.select();
              document.execCommand("copy");
              const c = document.getElementById("copied");
              c.style.display = "inline";
              setTimeout(() => c.style.display = "none", 2000);
            }
          </script>
        </body>
      </html>
    `);
  }

  let rawPath = e.parameter.path.trim();
  rawPath = rawPath.replace(/\//g, "\\");
  if (rawPath.startsWith("\\") && !rawPath.startsWith("\\\\")) {
    rawPath = "\\" + rawPath;
  }

  const esc = (s) =>
    String(s)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");

  const mberUrl = "mber://open/?path=" + encodeURIComponent(rawPath);

  return HtmlService.createHtmlOutput(
    `<script>window.location.href="${esc(mberUrl)}";</script>`
  );
}

function keepWarm() {
  // Keeps the script warm to reduce cold start delays
  // Set up a time-driven trigger to run this every 5 minutes
  Logger.log("warm");
}
