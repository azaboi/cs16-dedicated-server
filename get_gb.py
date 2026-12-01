import urllib.request, json

url = 'https://api.gamebanana.com/Core/Item/Data?itemtype=Mod&itemid=225333&fields=Files().aFiles()'
req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
try:
    with urllib.request.urlopen(req, timeout=10) as resp:
        data = json.loads(resp.read())
    print(data)
except Exception as e:
    print('Error:', e)
