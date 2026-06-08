$files = Get-ChildItem -Path "c:\Site4people_allwebpages\pagesnaame" -Filter "*.html"

$newLogo = '<a href="../index.html" class="logo" style="display:flex; align-items:center; gap:10px; text-decoration:none;"><img src="../logo-original.jpg" alt="Site4People Logo" class="logo-img" style="height:42px; width:auto;"><span class="logo-text" style="font-family:''Poppins'', sans-serif; font-size:1.42rem; font-weight:600; color:#fff; letter-spacing:-0.5px;">Site4People</span></a>'

$contactSection = @"
  <!-- ─── CONTACT US SECTION ────────────────────────────────────────── -->
  <section id="contact-section" style="padding: 60px 5%; max-width: 1200px; margin: 0 auto;">
    <div style="max-width:600px; margin:0 auto; background:#ffffff; padding:40px; border-radius:12px; box-shadow:0 10px 30px rgba(0,0,0,0.08); border-top:4px solid #1e3a8a;">
      <h2 style="text-align:center; font-family:'Playfair Display', serif; font-size:2rem; margin-bottom:10px; color:#1e3a8a;">Contact Us</h2>
      <p style="text-align:center; color:#475569; margin-bottom:30px;">Get in touch with our team directly. Submit your details below.</p>
      <form onsubmit="handleMainContactSubmit(event)" style="display:flex; flex-direction:column; gap:15px;">
        <input type="text" placeholder="Full Name" required style="width:100%; padding:14px; border-radius:8px; border:1px solid #cbd5e1; font-size:1rem; outline:none; font-family:'Plus Jakarta Sans', sans-serif;">
        <input type="email" placeholder="Email Address" required style="width:100%; padding:14px; border-radius:8px; border:1px solid #cbd5e1; font-size:1rem; outline:none; font-family:'Plus Jakarta Sans', sans-serif;">
        <input type="tel" placeholder="Mobile No." required pattern="[0-9]{10}" style="width:100%; padding:14px; border-radius:8px; border:1px solid #cbd5e1; font-size:1rem; outline:none; font-family:'Plus Jakarta Sans', sans-serif;">
        <textarea placeholder="Professional Summary" required minlength="10" rows="4" style="width:100%; padding:14px; border-radius:8px; border:1px solid #cbd5e1; font-size:1rem; resize:vertical; outline:none; font-family:'Plus Jakarta Sans', sans-serif;"></textarea>
        <button type="submit" style="padding:14px; border-radius:8px; border:none; background:#1e3a8a; color:#fff; font-weight:bold; cursor:pointer; font-size:1rem; transition:background 0.3s; margin-top:10px;">Submit Profile</button>
        <div class="success-msg" style="display:none; color:#166534; font-size:1rem; text-align:center; margin-top:10px; font-weight:600; background:#f0fdf4; padding:10px; border-radius:6px; border:1px solid #22c55e;">Thank you! Your profile has been sent.</div>
      </form>
    </div>
    <script>
      function handleMainContactSubmit(e) {
        e.preventDefault();
        const form = e.target;
        const btn = form.querySelector('button[type="submit"]');
        const successMsg = form.querySelector('.success-msg');
        btn.textContent = 'Sending...';
        btn.disabled = true;
        setTimeout(() => {
          successMsg.style.display = 'block';
          btn.textContent = 'Submit Profile';
          btn.disabled = false;
          form.reset();
          setTimeout(() => { successMsg.style.display = 'none'; }, 4000);
        }, 1200);
      }
    </script>
  </section>
"@

foreach ($file in $files) {
    if ($file.Name -eq "index.html") { continue }
    
    $content = [System.IO.File]::ReadAllText($file.FullName)
    $modified = $false
    
    if ($content -match '<a href="#" class="logo">Site4People<span></span></a>') {
        $content = $content -replace '<a href="#" class="logo">Site4People<span></span></a>', $newLogo
        $modified = $true
    }
    
    if (-not $content.Contains('id="contact-section"')) {
        $content = $content -replace '(?i)<footer>', ($contactSection + "`n    <footer>")
        $modified = $true
    }
    
    if ($modified) {
        [System.IO.File]::WriteAllText($file.FullName, $content)
    }
}
Write-Output "All district files updated successfully."
