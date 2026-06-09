$directory = "c:\Site4people_allwebpages\pagesnaame"
$files = Get-ChildItem -Path $directory -Filter "*.html"
$updatedCount = 0

$responsiveCSS = @"

        /* --- Global Mobile-First Responsive Overrides --- */
        
        /* 1. Global Box Sizing & Viewport Overflow Safety */
        *, *::before, *::after {
            box-sizing: border-box !important;
        }
        
        html, body {
            max-width: 100vw !important;
            overflow-x: hidden !important;
            -webkit-text-size-adjust: 100%;
        }

        /* 2. Media & Images */
        img, video, iframe, embed, object {
            max-width: 100% !important;
            height: auto !important;
            display: block;
        }

        /* 3. Typography & Headings */
        h1, .hero-sec h1, .hero-section h1, #hero h1, .hero h1 {
            font-size: clamp(2rem, 6vw, 4rem) !important;
            line-height: 1.15 !important;
        }
        
        h2, .section-title {
            font-size: clamp(1.75rem, 5vw, 2.8rem) !important;
            line-height: 1.25 !important;
        }
        
        h3 {
            font-size: clamp(1.25rem, 4vw, 1.75rem) !important;
        }

        p, .section-desc, .editorial-content p {
            font-size: clamp(1rem, 2vw, 1.15rem) !important;
        }

        .site-logo, .brand, .logo {
            font-size: clamp(1.5rem, 4vw, 2.2rem) !important;
        }

        /* Responsive Breakpoints */
        @media (max-width: 768px) {
            /* 4. Layout Fixes: Convert Fixed-width & Grids */
            .history-grid, 
            .market-grid, 
            .grid-matrix, 
            .companies-grid, 
            .companies-cards-grid, 
            .card-grid,
            .history-cards-grid,
            .evolution-row,
            .features-grid {
                display: grid !important;
                grid-template-columns: 1fr !important;
                gap: 1.5rem !important;
            }
            
            /* Section and Container Spacing */
            section {
                padding: 3rem 1.5rem !important;
            }
            
            .container, .section-container, .wrapper {
                padding-left: 15px !important;
                padding-right: 15px !important;
                width: 100% !important;
                max-width: 100% !important;
            }
            
            /* Form Wrappers */
            .form-wrapper, 
            .form-container-inner, 
            .form-card-wrapper,
            .form-container {
                padding: 2rem 1.2rem !important;
                margin: 0 10px !important;
            }

            /* Timeline specific overrides */
            .timeline::after {
                left: 20px !important;
            }
            .timeline-container {
                width: 100% !important;
                padding-left: 3rem !important;
                padding-right: 0 !important;
            }
            .timeline-container.right {
                left: 0 !important;
            }
            .timeline-container::after {
                left: 12px !important;
            }
            
            /* Image banners */
            .section-banner-img {
                height: 250px !important;
                margin-bottom: 2rem !important;
            }

            /* 5. Forms full width */
            form, .field-row {
                width: 100% !important;
            }
            
            input, select, textarea, .form-control, .input-element {
                width: 100% !important;
                max-width: 100% !important;
                font-size: 16px !important; /* Prevents iOS zoom */
                padding: 14px !important;
            }
            
            .tel-wrapper, .input-box-wrapper {
                width: 100% !important;
                display: flex !important;
                flex-direction: row !important;
            }

            /* 6. Buttons & CTAs Touch-Friendly */
            .cta-btn, .hero-cta, .submit-btn, .action-submit-btn, button:not(#btt):not(.hamburger):not(.burger-btn):not(#searchBtn) {
                min-height: 48px !important; /* Minimum touch target size */
                padding: 14px 24px !important;
                font-size: 1.05rem !important;
                width: 100% !important;
                display: block !important;
                text-align: center !important;
                margin-top: 10px !important;
            }
            
            .cta-btn {
                width: auto !important;
                display: inline-block !important;
            }
            
            /* 7. Navigation Fixes if existing CSS missing */
            .hamburger, .burger-btn {
                display: flex !important;
                z-index: 1001 !important;
            }
            
            .nav-links, .nav-menu, #navWindowMenu, #navLinks {
                display: none;
                flex-direction: column !important;
                position: absolute !important;
                top: 100% !important;
                left: 0 !important;
                width: 100% !important;
                background-color: var(--primary-color, #1e3a8a) !important;
                padding: 1.5rem !important;
                z-index: 1000 !important;
            }
            
            .nav-links.active, .nav-links.show, #navWindowMenu.show, #navLinks.active {
                display: flex !important;
            }
        }
        
        /* Extra small devices */
        @media (max-width: 480px) {
            section {
                padding: 2.5rem 1rem !important;
            }
            .form-wrapper, .form-container-inner {
                padding: 1.5rem 1rem !important;
            }
        }
    </style>
"@

foreach ($file in $files) {
    $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
    
    # Check if already has overrides
    if ($content.Contains("/* --- Global Mobile-First Responsive Overrides --- */")) {
        continue
    }
    
    # We find the last </style> tag in the head/styles and replace it
    $index = $content.LastIndexOf("</style>", [System.StringComparison]::OrdinalIgnoreCase)
    if ($index -ne -1) {
        $content = $content.Substring(0, $index) + $responsiveCSS + $content.Substring($index + 8)
        [System.IO.File]::WriteAllText($file.FullName, $content, [System.Text.Encoding]::UTF8)
        $updatedCount++
    }
}

Write-Output "Successfully made $updatedCount pages mobile responsive!"
