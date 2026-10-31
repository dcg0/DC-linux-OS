#!/usr/bin/env python3
"""Divide/reconstruye una ISO y verifica SHA-256. Solo biblioteca estándar."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import sys

BUFFER = 8 * 1024 * 1024
MIB = 1024 * 1024


def safe_name(value):
    if not isinstance(value, str) or not value or value in ('.', '..') or '/' in value or '\\' in value or Path(value).name != value:
        raise ValueError('El manifiesto contiene un nombre de archivo no seguro.')
    return value


def valid_hash(value):
    if not isinstance(value, str) or not re.fullmatch(r'[0-9a-f]{64}', value):
        raise ValueError('SHA-256 no válido en el manifiesto.')
    return value


def digest_file(path):
    digest = hashlib.sha256()
    with Path(path).open('rb') as stream:
        for block in iter(lambda: stream.read(BUFFER), b''):
            digest.update(block)
    return digest.hexdigest()


def split_iso(source, directory, part_bytes=1500 * MIB, expected_sha256=None, tag=None):
    source, directory = Path(source), Path(directory)
    if not source.is_file() or source.stat().st_size == 0:
        raise ValueError('La ISO debe ser un archivo existente y no vacío.')
    if not 0 < part_bytes < 2 * 1024 ** 3:
        raise ValueError('Cada parte debe medir más de cero y menos de 2 GiB.')
    if expected_sha256 is not None:
        valid_hash(expected_sha256)
    safe_name(source.name)
    directory.mkdir(parents=True, exist_ok=False)
    parts, total_hash, total_size = [], hashlib.sha256(), 0
    try:
        with source.open('rb') as stream:
            number = 1
            while True:
                first = stream.read(min(BUFFER, part_bytes))
                if not first:
                    break
                name = f'{source.name}.part{number:02d}'
                part_hash, size = hashlib.sha256(), 0
                with (directory / name).open('xb') as target:
                    block = first
                    while block:
                        target.write(block)
                        part_hash.update(block)
                        total_hash.update(block)
                        size += len(block)
                        if size == part_bytes:
                            break
                        block = stream.read(min(BUFFER, part_bytes - size))
                parts.append({'name': name, 'size_bytes': size, 'sha256': part_hash.hexdigest()})
                total_size += size
                print(f'Parte {number}: {size:,} bytes — {name}', flush=True)
                number += 1
        digest = total_hash.hexdigest()
        if expected_sha256 and digest != expected_sha256:
            raise ValueError('El hash de la ISO no coincide con el esperado; se canceló la división.')
        manifest = {
            'schema_version': 1,
            'hash_algorithm': 'sha256',
            'release_tag': tag,
            'iso': {'name': source.name, 'size_bytes': total_size, 'sha256': digest},
            'part_size_bytes': part_bytes,
            'parts': parts,
        }
        (directory / 'release-manifest.json').write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
        (directory / 'SHA256SUMS.parts').write_text(''.join(f"{p['sha256']}  {p['name']}\n" for p in parts), encoding='utf-8')
        (directory / (source.name + '.sha256')).write_text(f'{digest}  {source.name}\n', encoding='utf-8')
        print(f'ISO verificada: {digest}', flush=True)
        return manifest
    except BaseException:
        shutil.rmtree(directory)
        raise


def load_manifest(path):
    data = json.loads(Path(path).read_text(encoding='utf-8'))
    if data.get('schema_version') != 1 or data.get('hash_algorithm') != 'sha256':
        raise ValueError('Versión de manifiesto o algoritmo no compatible.')
    iso, parts = data['iso'], data['parts']
    safe_name(iso['name'])
    valid_hash(iso['sha256'])
    if not isinstance(iso['size_bytes'], int) or iso['size_bytes'] <= 0 or not parts:
        raise ValueError('Tamaño de ISO o lista de partes no válido.')
    names, total = set(), 0
    for part in parts:
        name = safe_name(part['name'])
        valid_hash(part['sha256'])
        if name in names or not isinstance(part['size_bytes'], int) or part['size_bytes'] <= 0:
            raise ValueError('Parte duplicada o tamaño no válido.')
        names.add(name)
        total += part['size_bytes']
    if total != iso['size_bytes']:
        raise ValueError('La suma de las partes no coincide con el tamaño de la ISO.')
    return data


def join_iso(manifest_path, output_directory, parts_directory=None):
    manifest_path = Path(manifest_path)
    data = load_manifest(manifest_path)
    parts_directory = Path(parts_directory) if parts_directory else manifest_path.parent
    output_directory = Path(output_directory)
    output_directory.mkdir(parents=True, exist_ok=True)
    destination = output_directory / data['iso']['name']
    partial = destination.with_name(destination.name + '.partial')
    if destination.exists() or partial.exists():
        raise FileExistsError(f'No se sobrescribirá un archivo existente: {destination} / {partial}')
    total_hash, total_size = hashlib.sha256(), 0
    try:
        with partial.open('xb') as target:
            for number, part in enumerate(data['parts'], 1):
                path = parts_directory / part['name']
                if not path.is_file() or path.stat().st_size != part['size_bytes']:
                    raise ValueError(f'Falta una parte o su tamaño es incorrecto: {path.name}')
                part_hash = hashlib.sha256()
                with path.open('rb') as source:
                    for block in iter(lambda: source.read(BUFFER), b''):
                        target.write(block)
                        part_hash.update(block)
                        total_hash.update(block)
                        total_size += len(block)
                if part_hash.hexdigest() != part['sha256']:
                    raise ValueError(f'Parte dañada: {path.name}. Descárgala otra vez.')
                print(f"Parte {number}/{len(data['parts'])} verificada", flush=True)
        if total_size != data['iso']['size_bytes'] or total_hash.hexdigest() != data['iso']['sha256']:
            raise ValueError('La ISO reconstruida no coincide con el manifiesto.')
        if destination.exists():
            raise FileExistsError(f'El archivo de destino ya existe: {destination}')
        os.rename(partial, destination)
    except BaseException:
        partial.unlink(missing_ok=True)
        raise
    print(f'ISO reconstruida y verificada: {destination}\nSHA-256: {total_hash.hexdigest()}', flush=True)
    return destination


def verify_iso(source, manifest_path):
    data = load_manifest(manifest_path)
    source = Path(source)
    if source.stat().st_size != data['iso']['size_bytes'] or digest_file(source) != data['iso']['sha256']:
        raise ValueError('La ISO no coincide con el tamaño o SHA-256 del manifiesto.')
    print(f'ISO verificada: {source}', flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest='command', required=True)
    split = sub.add_parser('split', help='Crear partes y manifiesto; la carpeta de salida no debe existir.')
    split.add_argument('iso', type=Path)
    split.add_argument('directory', type=Path)
    split.add_argument('--part-size-mib', type=int, default=1500)
    split.add_argument('--expected-sha256')
    split.add_argument('--tag')
    join = sub.add_parser('join', help='Reconstruir y verificar todas las partes y la ISO final.')
    join.add_argument('--manifest', type=Path, required=True)
    join.add_argument('--output-dir', type=Path, default=Path('.'))
    join.add_argument('--parts-dir', type=Path)
    verify = sub.add_parser('verify', help='Verificar una ISO ya reconstruida.')
    verify.add_argument('iso', type=Path)
    verify.add_argument('--manifest', type=Path, required=True)
    args = parser.parse_args()
    try:
        if args.command == 'split':
            split_iso(args.iso, args.directory, args.part_size_mib * MIB, args.expected_sha256, args.tag)
        elif args.command == 'join':
            join_iso(args.manifest, args.output_dir, args.parts_dir)
        else:
            verify_iso(args.iso, args.manifest)
    except (OSError, ValueError, KeyError, TypeError) as error:
        print(f'Error: {error}', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
