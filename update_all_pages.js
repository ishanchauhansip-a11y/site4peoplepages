const fs = require('fs');
const path = require('path');

const DIRECTORY = path.join(__dirname, 'pagesnaame');

function updateFiles() {
    const files = fs.readdirSync(DIRECTORY);
    let updatedCount = 0;

    files.forEach(file => {
        if (path.extname(file).toLowerCase() === '.html') {
            const filePath = path.join(DIRECTORY, file);
            let content = fs.readFileSync(filePath, 'utf8');
            let modified = false;

            // 1. Add Poppins font if missing
            if (!content.includes('family=Poppins')) {
                content = content.replace(/<link href="https:\/\/fonts\.googleapis\.com\/css2\?family=Inter/g, '<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">\n  <link href="https://fonts.googleapis.com/css2?family=Inter');
                modified = true;
            }

            // 2. Change Playfair Display to Poppins for logo-text
            if (content.includes("font-family: 'Playfair Display', serif;")) {
                // Update logo text CSS definition
                content = content.replace(/\.logo-text\s*\{[\s\S]*?\}/g, `.logo-text {
      font-family: 'Poppins', sans-serif;
      font-size: 1.42rem;
      font-weight: 600;
      color: #ffffff;
      letter-spacing: -0.5px;
    }`);
                modified = true;
            }
            
            // Note: index.html has already been updated if we run it separately, or we can just run it on all.

            if (modified) {
                fs.writeFileSync(filePath, content, 'utf8');
                updatedCount++;
            }
        }
    });

    console.log(`Update completed!`);
    console.log(`Updated files: ${updatedCount}`);
}

updateFiles();
