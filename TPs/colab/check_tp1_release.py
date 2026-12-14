#!/usr/bin/env python3
"""Audit the native TP1 student notebook and compact bundle without executing answers."""
from pathlib import Path
import argparse
import hashlib
import json
import re
import zipfile


def audit(root):
    root = Path(root)
    notebook = json.loads((root / 'src/TP1.ipynb').read_text())
    cells = notebook['cells']
    assert notebook['metadata']['kernelspec']['name'] == 'ir', 'Notebook must select R'
    scaffolds = []
    for cell in cells:
        tags = cell.get('metadata', {}).get('tags', [])
        assert not {'solution','complete_mode','instructor-only','teacher-only'}.intersection(tags), 'Answer cell present'
        if 'scaffold' in tags:
            scaffolds.extend(t for t in tags if t.startswith('exercise-'))
        if cell['cell_type'] == 'code':
            assert not cell.get('outputs'), 'Saved execution output must not ship to students'
            assert cell.get('execution_count') is None, 'Saved execution count present'
        source = cell.get('source', '')
        source = ''.join(source) if isinstance(source, list) else source
        assert not re.search(r'(?i)instructor-review|adjacent (?:tagged )?solution|instructor correction', source), 'Instructor-only prose remains'
    assert scaffolds == [f'exercise-{i:02d}' for i in range(1,11)], scaffolds
    for line in (root / 'SHA256SUMS').read_text().splitlines():
        digest, name = line.split('  ', 1)
        assert hashlib.sha256((root / name).read_bytes()).hexdigest() == digest, f'Checksum mismatch: {name}'
    with zipfile.ZipFile(root / 'TP1_colab_bundle.zip') as archive:
        assert archive.testzip() is None, 'Corrupt zip'
        names = archive.namelist()
        for name in names:
            assert name.startswith('TP1_colab/') and '..' not in Path(name).parts, 'Unsafe zip member'
            assert not re.search(r'(?i)instructor|solution|\.ipynb$|Y_test|(?:^|/)submission\.csv$', name), f'Private artifact: {name}'
        for prefix, manifest in [('TP1_colab/data/', 'TP1_colab/DATA_MANIFEST.json'),
                                 ('TP1_colab/kaggle/', 'TP1_colab/kaggle/MANIFEST.json')]:
            data = json.loads(archive.read(manifest))
            for name, details in data['files'].items():
                content = archive.read(prefix + name)
                assert len(content) == details['bytes'], name
                assert hashlib.sha256(content).hexdigest() == details['sha256'], name
        for name in ['utils.R','data/expression.csv.gz','data/metadata.csv','data/genes.csv','data/split.csv',
                     'kaggle/expression_train.csv.gz','kaggle/expression_test.csv.gz','kaggle/labels.csv','kaggle/sample_submission.csv']:
            assert 'TP1_colab/' + name in names, name
    print(f'PASS: {len(cells)} cells, ten student exercises, zero answer cells or saved outputs; bundle/data hashes verified.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--tp1', type=Path, default=Path(__file__).resolve().parents[1] / 'R_TP1')
    args = parser.parse_args()
    audit(args.tp1)
