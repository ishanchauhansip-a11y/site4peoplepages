const fs = require('fs');
const path = require('path');

const DIRECTORY = path.join(__dirname, 'pagesnaame');
const SCRIPT_TAG = '<script src="job-form.js" defer></script>';

function injectScript() {
    try {
        const files = fs.readdirSync(DIRECTORY);
        let updatedCount = 0;
        let skippedCount = 0;

        files.forEach(file => {
            if (path.extname(file).toLowerCase() === '.html') {
                const filePath = path.join(DIRECTORY, file);
                let content = fs.readFileSync(filePath, 'utf8');

                // Check if already injected
                if (content.includes('job-form.js')) {
                    skippedCount++;
                    return;
                }

                // Inject right before </body>
                if (content.includes('</body>')) {
                    content = content.replace('</body>', `${SCRIPT_TAG}\n</body>`);
                    fs.writeFileSync(filePath, content, 'utf8');
                    updatedCount++;
                } else {
                    // Fallback to end of file if no </body> is found
                    content = content + `\n${SCRIPT_TAG}`;
                    fs.writeFileSync(filePath, content, 'utf8');
                    updatedCount++;
                }
            }
        });

        console.log(`Injection completed!`);
        console.log(`Updated files: ${updatedCount}`);
        console.log(`Skipped (already containing script): ${skippedCount}`);
    } catch (err) {
        console.error('Error during script injection:', err);
    }
}

injectScript();
