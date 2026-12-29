"""Read-only check of native package layout, requiring only Python 3."""
import csv, hashlib, struct, sys, zipfile
from pathlib import Path
out=csv.writer(sys.stdout,delimiter='\t',lineterminator='\n')
out.writerow(['directory','name','bytes','sha256','dex_count','abi','so_sha256','so_is_stored','data_offset','elf_load_alignment','vaddr_minus_offset_mod_16384','resources_sha256'])
for d in sys.argv[1:]:
    for path in sorted(Path(d).glob('accelerometer-*.apk')):
        data=path.read_bytes()
        with zipfile.ZipFile(path) as apk:
            names=apk.namelist()
            libs=[n for n in names if n.endswith('.so')]
            assert libs
            for name in libs:
                z=apk.getinfo(name)
                offset=z.header_offset + 30 + sum(struct.unpack_from('<HH',data,z.header_offset+26))
                so=apk.read(name)
                assert data[offset:offset+z.file_size]==so and so[:4]==b'\x7fELF'
                big=so[4]==2
                start=struct.unpack_from('<Q' if big else '<I',so,32 if big else 28)[0]
                size,num=struct.unpack_from('<HH',so,54 if big else 42)
                loads=[]
                for index in range(num):
                    row=struct.unpack_from('<IIQQQQQQ' if big else '<IIIIIIII',so,start+size*index)
                    if row[0]==1:
                        delta=row[3]-row[2] if big else row[2]-row[1]
                        loads.append((hex(row[-1]),hex(delta%16384)))
                assert loads
                out.writerow([path.parent.name,path.name,len(data),hashlib.sha256(data).hexdigest(),sum(n.endswith('.dex') for n in names),name.split('/')[1],hashlib.sha256(so).hexdigest(),z.compress_type==0,hex(offset),','.join(a for a,_ in loads),','.join(a for _,a in loads),hashlib.sha256(apk.read('resources.arsc')).hexdigest()])
