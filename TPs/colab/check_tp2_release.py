#!/usr/bin/env python3
"""Audit the native TP2 student notebook and its compact runtime; no execution of answers."""
from pathlib import Path
import argparse,hashlib,json,re,zipfile


def audit(root):
    root=Path(root)
    notebook=json.loads((root/'src/TP2.ipynb').read_text())
    assert notebook['metadata']['kernelspec']['name']=='ir','R kernel required'
    assert set(notebook['metadata']) <= {'kernelspec','language_info','colab'},'Private execution metadata'
    scaffolds=[]
    for cell in notebook['cells']:
        tags=cell.get('metadata',{}).get('tags',[])
        assert not {'solution','complete_mode','instructor-only','teacher-only'}.intersection(tags),'Answer cell'
        if 'scaffold' in tags:scaffolds.extend(t for t in tags if t.startswith('exercise-'))
        if cell['cell_type']=='code':
            assert cell.get('outputs')==[],'Saved output'
            assert cell.get('execution_count') is None,'Saved execution count'
        source=cell.get('source','');source=''.join(source) if isinstance(source,list) else source
        assert not re.search(r'(?i)instructor-review|adjacent (?:executable |tagged )?solutions?|private instructor|brief measured comparison',source),'Private prose'
        assert '/Users/' not in source,'Private local path'
    assert scaffolds==[f'exercise-{i:02d}' for i in range(1,11)],scaffolds
    for line in (root/'SHA256SUMS').read_text().splitlines():
        digest,name=line.split('  ',1)
        assert hashlib.sha256((root/name).read_bytes()).hexdigest()==digest,f'Checksum: {name}'
    with zipfile.ZipFile(root/'TP2_colab_bundle.zip') as archive:
        assert archive.testzip() is None,'Corrupt zip'
        members=archive.namelist()
        assert len(set(members))==len(members),'Duplicate archive members'
        for name in members:
            assert name.startswith('TP2_colab/') and '..' not in Path(name).parts and '\\' not in name,'Unsafe path'
            assert not re.search(r'(?i)instructor|solution|\.ipynb$|\.html$|execution|predictions|coefficients|metrics',name),name
        required={'TP2_colab/utils.R','TP2_colab/README.md','TP2_colab/SHA256SUMS',
                  'TP2_colab/data/tp2_data.rds','TP2_colab/data/PROVENANCE.json',
                  'TP2_colab/data/signature_metadata.csv','TP2_colab/data/DATA_MANIFEST.json',
                  'TP2_colab/data/SHA256SUMS'}
        assert set(members)==required,(set(members)-required,required-set(members))
        for prefix,inventory in [('TP2_colab/','TP2_colab/SHA256SUMS'),('TP2_colab/data/','TP2_colab/data/SHA256SUMS')]:
            for line in archive.read(inventory).decode().splitlines():
                digest,name=line.split('  ',1)
                assert hashlib.sha256(archive.read(prefix+name)).hexdigest()==digest,name
        manifest=json.loads(archive.read('TP2_colab/data/DATA_MANIFEST.json'))
        for name,details in manifest['files'].items():
            content=archive.read('TP2_colab/data/'+name)
            assert len(content)==details['bytes'] and hashlib.sha256(content).hexdigest()==details['sha256'],name
        first=next(c for c in notebook['cells'] if c['cell_type']=='code')['source']
        first=''.join(first) if isinstance(first,list) else first
        for name in members:
            assert f'"{name}"="{hashlib.md5(archive.read(name)).hexdigest()}"' in first,'Setup/bundle mismatch: '+name
        assert 'setup_tp2_packages <- function()' in archive.read('TP2_colab/utils.R').decode()
    public_files={p.relative_to(root).as_posix() for p in root.rglob('*') if p.is_file()}
    expected={'src/TP2.ipynb','TP2_colab_bundle.zip','README.md','RELEASE.json','SHA256SUMS'}
    assert public_files==expected,('Unexpected public files',public_files-expected)
    print(f'PASS: {len(notebook["cells"])} cells, ten scaffolds, no answer cells or saved outputs; runtime/checksum/setup integrity verified.')


if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--tp2',type=Path,default=Path(__file__).resolve().parents[1]/'R_TP2')
    audit(parser.parse_args().tp2)
