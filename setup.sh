# 1. Créer une arborescence propre et déplacer le document Word
mkdir -p source scripts images
if [ -f "Mode d'emploi des Arcs v7.4.docx" ]; then
    mv "Mode d'emploi des Arcs v7.4.docx" source/
    echo "Fichier déplacé dans source/"
fi

# 2. Créer le script Python de conversion dans scripts/convert.py
cat << 'EOF' > scripts/convert.py
import os
import re
import mammoth
from pathlib import Path

DOCX_FILE = "source/Mode d'emploi des Arcs v7.4.docx"
OUTPUT_HTML = "index.html"
IMAGES_DIR = "images"

Path(IMAGES_DIR).mkdir(parents=True, exist_ok=True)
image_counter = 0

def convert_image(image):
    global image_counter
    image_counter += 1
    extension = image.content_type.split("/")[-1]
    if extension == "jpeg":
        extension = "jpg"
    filename = f"img_{image_counter:02d}.{extension}"
    filepath = os.path.join(IMAGES_DIR, filename)
    
    with image.open() as image_bytes:
        with open(filepath, "wb") as f:
            f.write(image_bytes.read())
    
    return {
        "src": f"{IMAGES_DIR}/{filename}",
        "loading": "lazy",
        "alt": f"Illustration {image_counter}"
    }

def make_phones_clickable(html):
    # Numéros français 0X XX XX XX XX
    html = re.sub(
        r'\b(0[1-9](?:[\s.]\d{2}){4})\b',
        lambda m: f'<a class="tel-link" href="tel:{re.sub(r"[^0-9]", "", m.group(1))}">{m.group(1)}</a>',
        html
    )
    # Numéros internationaux +33 / +39
    html = re.sub(
        r'(\+\d{2}[\s.]?\d[\s.]?\d{2}[\s.]?\d{2}[\s.]?\d{2}[\s.]?\d{2})',
        lambda m: f'<a class="tel-link" href="tel:{re.sub(r"[^0-9+]", "", m.group(1))}">{m.group(1)}</a>',
        html
    )
    return html

def main():
    print(f"Conversion de '{DOCX_FILE}'...")
    with open(DOCX_FILE, "rb") as docx_file:
        result = mammoth.convert_to_html(
            docx_file,
            convert_image=mammoth.images.img_element(convert_image)
        )
    
    body_html = make_phones_clickable(result.value)

    full_html = f"""<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="apple-mobile-web-app-title" content="Les Arcs">
    <title>Mode d’emploi – Appartement des Arcs</title>
    <style>
        :root {{
            --bg: #f5f5f7;
            --card: #ffffff;
            --text: #1d1d1f;
            --muted: #6e6e73;
            --accent: #0071e3;
            --border: #e5e5ea;
        }}
        @media (prefers-color-scheme: dark) {{
            :root {{
                --bg: #000000;
                --card: #1c1c1e;
                --text: #f5f5f7;
                --muted: #98989d;
                --accent: #0a84ff;
                --border: #38383a;
            }}
        }}
        * {{ box-sizing: border-box; }}
        body {{
            font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", "Segoe UI", Roboto, sans-serif;
            background-color: var(--bg);
            color: var(--text);
            margin: 0;
            padding: 16px;
            line-height: 1.55;
            font-size: 16px;
            -webkit-font-smoothing: antialiased;
        }}
        .container {{
            max-width: 760px;
            margin: 0 auto;
            background: var(--card);
            border-radius: 16px;
            padding: 20px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
        }}
        .quick-bar {{
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            padding-bottom: 16px;
            margin-bottom: 16px;
            border-bottom: 1px solid var(--border);
        }}
        .badge {{
            background: rgba(0, 113, 227, 0.12);
            color: var(--accent);
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 600;
            text-decoration: none;
        }}
        h1 {{ font-size: 24px; margin-top: 0; line-height: 1.25; }}
        h2 {{
            font-size: 20px;
            margin-top: 28px;
            padding-bottom: 6px;
            border-bottom: 1px solid var(--border);
            color: var(--accent);
        }}
        h3 {{ font-size: 17px; margin-top: 20px; }}
        p, li {{ font-size: 15.5px; }}
        ul, ol {{ padding-left: 20px; }}
        li {{ margin-bottom: 6px; }}
        img {{
            max-width: 100%;
            height: auto;
            border-radius: 12px;
            margin: 12px 0;
            display: block;
            border: 1px solid var(--border);
        }}
        a {{ color: var(--accent); text-decoration: none; }}
        a.tel-link {{
            font-weight: 600;
            white-space: nowrap;
            border-bottom: 1px dotted var(--accent);
        }}
        table {{
            width: 100%;
            border-collapse: collapse;
            margin: 12px 0;
        }}
        td, th {{
            padding: 8px;
            border: 1px solid var(--border);
            vertical-align: top;
        }}
        .search-box {{
            width: 100%;
            padding: 12px 14px;
            font-size: 16px;
            border-radius: 12px;
            border: 1px solid var(--border);
            background: var(--bg);
            color: var(--text);
            margin-bottom: 16px;
            outline: none;
        }}
        .search-box:focus {{ border-color: var(--accent); }}
    </style>
</head>
<body>
    <div class="container">
        <input type="text" id="searchInput" class="search-box" placeholder="Rechercher (wifi, parking, eau, restau, clé...)">
        <div class="quick-bar">
            <a href="tel:0966856726" class="badge">Appart : 09 66 85 67 26</a>
            <span class="badge">Wi-Fi : Xmas / joyeuxnoel</span>
            <a href="https://maps.google.com/?q=45.595697,6.792472" target="_blank" class="badge">GPS / Maps</a>
        </div>
        <div id="content">
            {body_html}
        </div>
    </div>
    <script>
        const searchInput = document.getElementById('searchInput');
        const content = document.getElementById('content');
        searchInput.addEventListener('input', function() {{
            const query = this.value.toLowerCase().trim();
            const blocks = content.querySelectorAll('p, li, tr');
            blocks.forEach(el => {{
                if (!query) {{
                    el.style.display = '';
                    el.style.backgroundColor = '';
                }} else if (el.textContent.toLowerCase().includes(query)) {{
                    el.style.display = '';
                    el.style.backgroundColor = 'rgba(0, 113, 227, 0.12)';
                }} else {{
                    el.style.display = 'none';
                }}
            }});
        }});
    </script>
</body>
</html>
"""

    with open(OUTPUT_HTML, "w", encoding="utf-8") as f:
        f.write(full_html)
    print(f"Succès : '{OUTPUT_HTML}' généré avec {image_counter} images.")

if __name__ == "__main__":
    main()
EOF

# 3. Créer un fichier .gitignore propre (pour macOS / Python)
cat << 'EOF' > .gitignore
.DS_Store
__pycache__/
*.pyc
EOF

# 4. Installer mammoth et lancer la conversion
pip3 install --quiet mammoth
python3 scripts/convert.py

# 5. Initialiser Git et pousser sur GitHub
git init
git branch -M main
git remote add origin https://github.com/sebnoel/LesArcs.git 2>/dev/null || git remote set-url origin https://github.com/sebnoel/LesArcs.git
git add .
git commit -m "Conversion du mode d'emploi v7.4 en HTML mobile"
git push -u origin main