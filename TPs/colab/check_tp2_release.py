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
    expected={'src/TP2.ipynb','TP2_colab_bundle.zip','README.md','RELEASE.json','SHA256SUMS',
              'src/TP2_solution.ipynb','TP2_solution.html'}
    assert public_files==expected,('Unexpected public files',public_files-expected)
    # Published corrections: same ten exercises, correction after each blank statement, outputs kept.
    solution=json.loads((root/'src/TP2_solution.ipynb').read_text())
    assert solution['metadata']['kernelspec']['name']=='ir','Solution notebook must select R'
    first_student=next(c for c in notebook['cells'] if c['cell_type']=='code')['source']
    first_solution=next(c for c in solution['cells'] if c['cell_type']=='code')['source']
    assert first_solution==first_student,'Solution setup must match the student setup cell'
    pairs={}
    for cell in solution['cells']:
        tags=cell.get('metadata',{}).get('tags',[])
        for tag in tags:
            if tag.startswith('exercise-'):
                kind='solution' if 'solution' in tags else 'scaffold' if 'scaffold' in tags else None
                if kind:pairs.setdefault(tag,set()).add(kind)
        source=cell.get('source','');source=''.join(source) if isinstance(source,list) else source
        assert 'Instructor-review' not in source and '/Users/' not in source,'Private prose or path in correction'
    assert all(v=={'scaffold','solution'} for v in pairs.values()) and len(pairs)==10,pairs
    html_text=(root/'TP2_solution.html').read_text()
    assert html_text.startswith('<!DOCTYPE html>') and 'Instructor-review' not in html_text
    assert html_text.count('data:image/png')>=20,'Correction HTML lost its figures'
    declared={line.split('  ',1)[1] for line in (root/'SHA256SUMS').read_text().splitlines()}
    on_disk={p.relative_to(root).as_posix() for p in root.rglob('*') if p.is_file() and p.name!='SHA256SUMS'}
    assert declared==on_disk,('SHA256SUMS coverage',declared^on_disk)
    print(f'PASS: {len(notebook["cells"])} cells, ten scaffolds, no answer cells or saved outputs; runtime/checksum/setup integrity verified; TP2 corrections verified.')


if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--tp2',type=Path,default=Path(__file__).resolve().parents[1]/'R_TP2')
    audit(parser.parse_args().tp2)
