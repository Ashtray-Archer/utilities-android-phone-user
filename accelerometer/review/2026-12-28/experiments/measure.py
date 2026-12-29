import hashlib, zlib, pathlib, csv
raw = pathlib.Path('masks.bin').read_bytes()
index = list(csv.DictReader(open('masks.tsv'), delimiter='\t'))
assert len(index) == len({(r['character'], r['scale']) for r in index})
assert sum(int(r['bytes']) for r in index) == len(raw)
assert all(int(r['occupied'])>0 for r in index)
coded = zlib.compress(raw, 9)
assert zlib.decompress(coded) == raw
print('mask_count',len(index))
print('all_mask_bytes',len(raw))
print('zlib_level_9_bytes',len(coded))
print('sha256_uncompressed',hashlib.sha256(raw).hexdigest())
