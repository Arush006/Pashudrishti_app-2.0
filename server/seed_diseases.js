// Quick seed script to populate diseases table
import mysql from 'mysql2/promise';
import dotenv from 'dotenv';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

dotenv.config({ path: join(__dirname, '.env') });

const dbConfig = {
  host: process.env.DB_HOST || '127.0.0.1',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'pashudrishti',
  port: parseInt(process.env.DB_PORT || '3306'),
};

async function seed() {
  let conn;
  try {
    conn = await mysql.createConnection(dbConfig);
    console.log('✅ Connected to MySQL');

    // Check if data already exists
    const [rows] = await conn.execute('SELECT COUNT(*) AS cnt FROM diseases');
    if (rows[0].cnt > 0) {
      console.log(`ℹ️  Diseases table already has ${rows[0].cnt} records. Skipping seed.`);
      await conn.end();
      return;
    }

    // Insert disease data (matching existing schema: name, description, treatment)
    const diseases = [
      ['Mastitis', 'Inflammation of udder/mammary gland. Symptoms: Udder swelling, Milk discoloration, Fever, Reduced milk production.', 'Antibiotics (Amoxicillin, Ampicillin), Supportive care. Duration: 7-14 days. Estimated cost: ₹800-1500.'],
      ['FMD', 'Foot and Mouth Disease - highly contagious. Symptoms: Blisters in mouth, Lameness, Fever, Drooling.', 'Supportive care, Anti-inflammatory, Antiseptic dressing. Duration: 10-14 days. Estimated cost: ₹1000-2000.'],
      ['LSD', 'Lumpy Skin Disease - viral infection. Symptoms: Skin lesions, Lymph node enlargement, Fever, Reduced milk production.', 'Supportive care, Antibiotics, Treat secondary infections. Duration: 14-21 days. Estimated cost: ₹1500-2500.'],
      ['Lumpy Skin Disease', 'Lumpy Skin Disease caused by capripoxvirus. Symptoms: Skin nodules, Fever, Lymph node swelling, Weight loss.', 'Supportive care, Vaccination, Stress management. Duration: 21-30 days. Estimated cost: ₹2000-3000.'],
      ['Pneumonia', 'Respiratory infection in cattle. Symptoms: Cough, Fever, Nasal discharge, Difficult breathing.', 'Respiratory antibiotics, Rest, Nutritious feed. Duration: 5-7 days. Estimated cost: ₹400-800.'],
      ['Diarrhea', 'Gastrointestinal disorder. Symptoms: Loose stool, Weight loss, Dehydration, Reduced appetite.', 'ORS (Oral Rehydration Solution), Probiotics, Dietary adjustment. Duration: 3-5 days. Estimated cost: ₹300-500.'],
      ['Foot Rot', 'Bacterial foot infection. Symptoms: Limping, Foot odor, Swelling, Difficulty walking.', 'Foot trimming, Antiseptic wash, Antibiotics. Duration: 7-10 days. Estimated cost: ₹500-1000.'],
      ['Anemia', 'Low red blood cell count. Symptoms: Pale mucous membranes, Weakness, Poor appetite, Weight loss.', 'Iron supplements, Nutritious feed, Blood transfusion if severe. Duration: 14-21 days. Estimated cost: ₹1000-2000.'],
      ['Anthrax', 'Acute bacterial disease caused by Bacillus anthracis. Symptoms: Sudden death, Bloody discharge, High fever, Swelling.', 'Penicillin antibiotics, Anti-anthrax serum. Prevention: Annual vaccination. Duration: Immediate treatment required.'],
      ['Black Quarter', 'Acute infectious disease affecting young cattle. Symptoms: High fever, Lameness, Swelling in muscles, Crepitating swelling.', 'Penicillin, Anti-BQ serum. Prevention: Vaccination at 6 months. Duration: 3-5 days treatment.'],
    ];

    const insertQuery = 'INSERT INTO diseases (name, description, treatment) VALUES (?, ?, ?)';

    for (const disease of diseases) {
      await conn.execute(insertQuery, disease);
    }

    console.log(`✅ Seeded ${diseases.length} diseases successfully!`);
    
    // Verify
    const [verify] = await conn.execute('SELECT id, name FROM diseases');
    console.log('📋 Diseases in database:');
    verify.forEach(d => console.log(`   ${d.id}. ${d.name}`));

    await conn.end();
    console.log('🎉 Database seeding complete!');
  } catch (err) {
    console.error('❌ Seed error:', err.message);
    if (conn) await conn.end();
    process.exit(1);
  }
}

seed();
