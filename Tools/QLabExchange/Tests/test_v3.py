"""Run with PYTHONPATH=Engine python3 Tests/test_v3.py."""
from pathlib import Path
from exchange import convert, fields, workspace, inventory

root = Path(__file__).resolve().parents[1]
base = (root / 'Modelos locais/Default v3.cues').read_bytes()


def settings(parsed):
    objects = parsed[1]['$objects']

    def read(ref):
        value = objects[ref.data]
        if isinstance(value, dict) and 'NS.keys' in value:
            return {k: read(v) for k, v in fields(objects, value).items()}
        return value
    return read(parsed[3]['settings'])


def scripts(parsed):
    objects = parsed[-1]['$objects']
    return sorted(objects[x['source'].data] for x in objects
                  if isinstance(x, dict) and 'source' in x and 'cueTarget' in x)


for version in (4, 5):
    data = (root.parents[1] / f'Templates/Default v{version}.qlab{version}').read_bytes()
    source = workspace(data)
    result = workspace(convert(data, base, 'Teste')[0])
    old, new = settings(source), settings(result)
    for k in ('startCueNumber', 'doStartOnOpen', 'panicDuration', 'autoNumber'):
        assert new['General'][k] == old['General'][k], k
    for key, shortcut in new['Key Map'].items():
        assert shortcut == old['Key Map'][key], key
    assert scripts(source) == scripts(result)
    z = result[-1]['$objects']
    lists = z[z[z[result[-1]['$top']['root'].data]['cues'].data]['NS.objects'][2].data]
    assert z[lists['name'].data] == 'Script Cart'
    assert z[lists['groupMode'].data] == 0 and 'cart' not in lists
    assert len(z[lists['cues'].data]['NS.objects']) == 60
    print(version, '→ 3 OK', len(inventory(result[-1])), len(scripts(result)), len(new['Key Map']))
