import { PGlite } from '@electric-sql/pglite'
import { readFile } from 'node:fs/promises'
import assert from 'node:assert/strict'

const db = new PGlite()
try {
  const sql = await readFile(new URL('./report.sql', import.meta.url), 'utf8')
  await db.exec('BEGIN READ ONLY')
  const { rows } = await db.query(sql)
  const actual = rows.map(({day, ...values}) => [
    day.toISOString().slice(0, 10),
    ...Object.values(values).map(v => v === null ? null : Number(v))
  ])
  assert.deepEqual(actual, [
    ['2026-03-01',300,3,3,100,15,null],
    ['2026-03-02',400,3,2,133.33,20,33.33],
    ['2026-03-03',0,0,0,null,0,0]
  ])
  console.table(rows)
  await db.exec('ROLLBACK')
} finally {
  await db.close()
}
