# Качаем приложение к лабораторной №2 из открытой папки курса с яндекс диска.

import hashlib
import json
import subprocess
import tempfile
import urllib.parse
import zipfile

query = urllib.parse.urlencode({
    'public_key': 'https://disk.yandex.ru/d/VqykaexBmEB_VQ',
    'path': '/Лабораторные работы/Storage',
})

api = 'https://cloud-api.yandex.net/v1/disk/public/resources/download?'

curl = ['curl', '-fsSL', '--proto', '=https', '--max-time', '180', '--retry', '2']

link = json.loads(subprocess.check_output(curl + [api + query]))['href']

with tempfile.TemporaryFile() as tmp:
    subprocess.run(curl + [link], stdout=tmp, check=True)

    with zipfile.ZipFile(tmp) as archive:
        # Яндекс формирует ZIP заново. Сверяем имена и данные без временных меток.
        digest = hashlib.sha256()
        files = sorted(n for n in archive.namelist() if not n.endswith('/'))

        for name in files:
            digest.update(name.encode() + b'\0' + hashlib.sha256(archive.read(name)).digest())

        if digest.hexdigest() != '989af4fe0d894490d3d52170bf9688e9d18bbe527dd94d669c1f929ad4d3e44f':
            raise ValueError('Состав Storage изменился. Проверьте материалы курса.')

        archive.extractall(members=files)
