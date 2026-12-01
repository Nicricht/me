/// <reference types="node" />
import { describe, expect, it } from 'vitest';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { novedades } from './novedades';
import { seedOfertas, seedUsuarios } from './seed';

describe('Migración de datos EP1', () => {
  it('conserva las 21 ofertas y sus identificadores originales', () => {
    expect(seedOfertas).toHaveLength(21);
    expect(seedOfertas[0]).toMatchObject({
      id: 'of-001',
      carrera: 'Ingeniería en Informática',
      institucion: 'IP DUOC UC',
      comuna: 'Concepción',
      arancel: 2190000,
    });
    expect(seedOfertas.at(-1)).toMatchObject({
      id: 'of-021',
      institucion: 'Universidad Técnica Federico Santa María',
      comuna: 'Hualpén',
    });
    expect(new Set(seedOfertas.map((oferta) => oferta.id)).size).toBe(21);
  });

  it('incluye cuentas de ejemplo de los tres roles del proyecto original', () => {
    expect(seedUsuarios.map((usuario) => usuario.rol).sort()).toEqual([
      'Administrador',
      'Estudiante',
      'Orientador',
    ]);
  });
});


describe('Fotografías locales', () => {
  it('conserva los 21 archivos de ofertas y las fotografías de inicio y novedades', () => {
    const paths = [
      ...seedOfertas.map(oferta => oferta.imagen!.split('/img/')[1]),
      'general/hero-home.jpg',
      ...novedades.map(noticia => 'novedades/' + noticia.imagen),
    ];
    expect(new Set(paths).size).toBe(24);
    for (const path of paths) {
      const file = readFileSync(resolve(process.cwd(), 'public/img', path));
      expect(file.length, path).toBeGreaterThan(1000);
      expect(file.subarray(0, 2).toString('hex'), path).toBe('ffd8');
    }
  });
});
