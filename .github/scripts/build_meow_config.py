#!/usr/bin/env python3
"""生成 猫窝 Meow TV 的一键导入配置 meow-config.json。
输入：最新的 merged-sources-classified-r*.json + stream-check-r71.json
输出：meow-config.json（CatVod config.all.json 形状：sites + parses + lives）
"""
import json, glob, os, re

RAW = 'https://raw.githubusercontent.com/zjhstack/mytv-sources/main/'
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def latest_lib():
    files = []
    for p in glob.glob(os.path.join(ROOT, 'merged-sources-classified-r*.json')):
        m = re.search(r'-r(\d+)\.json$', p)
        if m:
            files.append((int(m.group(1)), p))
    if not files:
        raise SystemExit('no merged-sources-classified-r*.json found')
    return json.load(open(sorted(files)[-1], encoding='utf-8'))


def stream_verdicts():
    p = os.path.join(ROOT, 'stream-check-r71.json')
    if not os.path.exists(p):
        return {}
    return {x['key']: x.get('verdict', '') for x in json.load(open(p, encoding='utf-8'))}


def main():
    lib, verdict = latest_lib(), stream_verdicts()
    sites, direct, page = [], 0, 0
    for s in lib['sites']:
        v = verdict.get(s['key'], '')
        if v == 'PLAY_PAGE':
            pt = 2
            page += 1
        else:
            pt = 1
            direct += 1
        sites.append({
            'key': s['key'], 'name': s['name'], 'type': 1, 'api': s['api'],
            'searchable': 1, 'quickSearch': 1, 'filterable': 1,
            'playerType': pt, 'hide': 0,
        })

    keys = [s['key'] for s in sites]
    assert len(set(keys)) == len(keys), 'duplicate site key'

    cfg = {
        'sites': sites,
        'parses': [],
        'lives': [
            {'name': '国内高速（355条/140频道）', 'url': RAW + 'live-cn-speed5.m3u', 'type': 0},
            {'name': '全量地理分组（233组）', 'url': RAW + 'live-geo-lite.m3u', 'type': 0},
            {'name': '国际频道', 'url': RAW + 'live-geo-intl.m3u', 'type': 0},
        ],
        'rules': [],
        'ads': [],
    }

    out = os.path.join(ROOT, 'meow-config.json')
    with open(out, 'w', encoding='utf-8') as f:
        json.dump(cfg, f, ensure_ascii=False, indent=1)
    https = sum(1 for s in sites if s['api'].startswith('https'))
    print(f'sites={len(sites)} direct={direct} page={page} https={https} http={len(sites)-https}')


if __name__ == '__main__':
    main()
