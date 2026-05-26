#!/usr/bin/env node
//
// Push cards from erudo/erudo/Resources/seed_cards.json into the `erudoapp`
// Firestore database under the `cards` collection.
//
// - Doc IDs are zero-padded `order` (e.g. "0007") so listings stay sorted.
// - Idempotent: re-running upserts on the same IDs.
// - Never touches the (default) database.
//
// Auth: uses Application Default Credentials. Make sure you've run
//   gcloud auth application-default login
// at least once on this machine.
//
// Usage:
//   cd scripts && npm install && node seed-firestore.mjs

import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { dirname, resolve } from 'node:path';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PROJECT_ID = 'erudo-dev';
const DATABASE_ID = 'erudoapp';
const SEED_PATH = resolve(__dirname, '..', 'erudo', 'erudo', 'Resources', 'seed_cards.json');

function padOrder(order) {
  return String(order).padStart(4, '0');
}

async function main() {
  const app = initializeApp({
    credential: applicationDefault(),
    projectId: PROJECT_ID,
  });
  const db = getFirestore(app, DATABASE_ID);

  const raw = await readFile(SEED_PATH, 'utf8');
  const seed = JSON.parse(raw);
  if (!Array.isArray(seed.cards)) {
    throw new Error(`Expected { cards: [...] } in ${SEED_PATH}`);
  }

  console.log(`Seeding ${seed.cards.length} cards into ${PROJECT_ID}/${DATABASE_ID} (seed version ${seed.version})`);

  let batch = db.batch();
  let pending = 0;
  let written = 0;
  const FLUSH_AT = 400;

  for (const card of seed.cards) {
    const docId = padOrder(card.order);
    const ref = db.collection('cards').doc(docId);
    batch.set(
      ref,
      {
        order: card.order,
        archetype: card.archetype,
        headline: card.headline,
        bodyParagraphs: card.bodyParagraphs,
        sourcesText: card.sourcesText,
        topicTags: card.topicTags,
        deepDiveBodyParagraphs: card.deepDiveBodyParagraphs ?? null,
        seedVersion: seed.version,
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
    pending += 1;
    if (pending >= FLUSH_AT) {
      await batch.commit();
      written += pending;
      console.log(`  committed ${written}/${seed.cards.length}`);
      batch = db.batch();
      pending = 0;
    }
  }

  if (pending > 0) {
    await batch.commit();
    written += pending;
  }

  console.log(`✔ wrote ${written} cards to ${PROJECT_ID}/${DATABASE_ID}/cards`);
  process.exit(0);
}

main().catch((err) => {
  console.error('Seed failed:', err);
  process.exit(1);
});
