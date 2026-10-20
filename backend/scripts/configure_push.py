"""Create the local token encryption key without printing secrets or replacing .env."""
from pathlib import Path
from cryptography.fernet import Fernet

root = Path(__file__).resolve().parents[1]
path = root / '.env'
text = path.read_text(encoding='utf8') if path.exists() else (root / '.env.example').read_text(encoding='utf8')
lines = text.splitlines()
existing = next((line.partition('=')[2].strip() for line in lines if line.startswith('PUSH_TOKEN_ENCRYPTION_KEY=')), '')
if existing:
    Fernet(existing.encode())
else:
    lines = [line for line in lines if not line.startswith('PUSH_TOKEN_ENCRYPTION_KEY=')]
    lines.append('PUSH_TOKEN_ENCRYPTION_KEY=' + Fernet.generate_key().decode())
    path.write_text('\n'.join(lines) + '\n', encoding='utf8')
(root / 'secrets').mkdir(exist_ok=True)
print('Push encryption configuration ready; key was not printed.')
