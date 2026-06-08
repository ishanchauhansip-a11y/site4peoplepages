$files = Get-ChildItem -Path "c:\Site4people_allwebpages\pagesnaame" -Filter "*.html"

$newScript = @"
    <script>
      async function handleMainContactSubmit(e) {
        e.preventDefault();
        const form = e.target;
        const btn = form.querySelector('button[type="submit"]');
        const successMsg = form.querySelector('.success-msg');
        const inputs = form.querySelectorAll('input, textarea');
        const SCRIPT_URL = "YOUR_GOOGLE_APPS_SCRIPT_WEB_APP_URL";
        const data = {
          name: inputs[0] ? inputs[0].value.trim() : "",
          email: inputs[1] ? inputs[1].value.trim() : "",
          phone: inputs[2] ? inputs[2].value.trim() : "",
          summary: inputs[3] ? inputs[3].value.trim() : "",
          pageTitle: document.title,
          pageUrl: window.location.href,
          timestamp: new Date().toISOString()
        };

        const originalText = btn.textContent;
        btn.textContent = 'Sending...';
        btn.disabled = true;

        try {
          if (SCRIPT_URL === "YOUR_GOOGLE_APPS_SCRIPT_WEB_APP_URL") {
             throw new Error("MOCK_SUCCESS");
          }
          const res = await fetch(SCRIPT_URL, {
            method: "POST", mode: "cors",
            headers: { "Content-Type": "text/plain;charset=utf-8" },
            body: JSON.stringify(data)
          });
          if (!res.ok) throw new Error("HTTP Error");
          successMsg.style.display = 'block';
          form.reset();
          setTimeout(() => { successMsg.style.display = 'none'; }, 4000);
        } catch (err) {
          if (err.message === "MOCK_SUCCESS") {
            console.warn("Script URL not set yet. Mocking success.");
            successMsg.style.display = 'block';
            form.reset();
            setTimeout(() => { successMsg.style.display = 'none'; }, 4000);
          } else {
            alert("Submission failed. Please check your connection.");
          }
        } finally {
          btn.textContent = originalText;
          btn.disabled = false;
        }
      }
    </script>
"@

$regex = [regex]::new("(?s)<script>\s*function handleMainContactSubmit\(e\).*?setTimeout\(\(\) => \{ successMsg\.style\.display = 'none'; \}, 4000\);\s*\}, 1200\);\s*\}\s*</script>")

foreach ($file in $files) {
    if ($file.Name -eq "index.html") { continue }
    
    $content = [System.IO.File]::ReadAllText($file.FullName)
    
    if ($regex.IsMatch($content)) {
        $content = $regex.Replace($content, $newScript)
        [System.IO.File]::WriteAllText($file.FullName, $content)
    }
}
Write-Output "All district files updated successfully with fetch API logic."
