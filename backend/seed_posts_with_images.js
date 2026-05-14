const pool = require('./db');
const https = require('https');
const http = require('http');
const fs = require('fs');
const path = require('path');

const UPLOADS_DIR = path.join(__dirname, 'uploads');

// Outdoor/camping images from picsum.photos (landscape category)
// Each entry: { seed, width, height } for deterministic images
const IMAGE_SOURCES = [
  { url: 'https://picsum.photos/seed/camping1/800/600', filename: 'post_seed_camping1.jpg' },
  { url: 'https://picsum.photos/seed/forest2/800/600',  filename: 'post_seed_forest2.jpg'  },
  { url: 'https://picsum.photos/seed/mountain3/800/600',filename: 'post_seed_mountain3.jpg'},
  { url: 'https://picsum.photos/seed/lake4/800/600',    filename: 'post_seed_lake4.jpg'    },
  { url: 'https://picsum.photos/seed/hike5/800/600',    filename: 'post_seed_hike5.jpg'    },
  { url: 'https://picsum.photos/seed/tent6/800/600',    filename: 'post_seed_tent6.jpg'    },
  { url: 'https://picsum.photos/seed/river7/800/600',   filename: 'post_seed_river7.jpg'   },
  { url: 'https://picsum.photos/seed/sunset8/800/600',  filename: 'post_seed_sunset8.jpg'  },
];

function downloadFile(url, dest) {
  return new Promise((resolve, reject) => {
    if (fs.existsSync(dest)) {
      console.log(`  [skip] already exists: ${path.basename(dest)}`);
      return resolve(dest);
    }
    const file = fs.createWriteStream(dest);
    const get = url.startsWith('https') ? https : http;
    const request = get.get(url, (response) => {
      // Follow redirects (picsum uses redirects)
      if (response.statusCode === 301 || response.statusCode === 302) {
        file.close();
        fs.unlinkSync(dest);
        return downloadFile(response.headers.location, dest).then(resolve).catch(reject);
      }
      if (response.statusCode !== 200) {
        file.close();
        fs.unlinkSync(dest);
        return reject(new Error(`HTTP ${response.statusCode} for ${url}`));
      }
      response.pipe(file);
      file.on('finish', () => { file.close(); resolve(dest); });
    });
    request.on('error', (err) => { fs.unlink(dest, () => {}); reject(err); });
  });
}

async function seedPostsWithImages() {
  console.log('\n=== Seeding test posts with images ===\n');

  // Ensure uploads dir exists
  if (!fs.existsSync(UPLOADS_DIR)) fs.mkdirSync(UPLOADS_DIR, { recursive: true });

  // 1. Download images
  console.log('📥 Downloading outdoor images...');
  const downloadedFiles = [];
  for (const src of IMAGE_SOURCES) {
    const dest = path.join(UPLOADS_DIR, src.filename);
    try {
      await downloadFile(src.url, dest);
      downloadedFiles.push({ filename: src.filename, path: dest });
      console.log(`  ✅ ${src.filename}`);
    } catch (e) {
      console.warn(`  ⚠️  Failed to download ${src.url}: ${e.message}`);
    }
  }

  if (downloadedFiles.length === 0) {
    console.error('No images downloaded. Aborting.');
    process.exit(1);
  }

  // 2. Get real users
  const [users] = await pool.query('SELECT id, nom FROM users LIMIT 6');
  if (users.length === 0) {
    console.error('No users found in DB.');
    process.exit(1);
  }
  console.log(`\n👥 Found ${users.length} users: ${users.map(u => u.nom).join(', ')}\n`);

  const u = (i) => users[i % users.length].id;

  // 3. Create posts with images
  const posts = [
    {
      userId: u(0),
      content: '🏕️ Week-end inoubliable en pleine nature ! Camping sous les étoiles à Ain Draham, la fraîcheur de la forêt de chênes-lièges, le chant des oiseaux au lever du soleil... Je recommande à 100% ! Qui veut venir la prochaine fois ? 🌲✨',
      images: [downloadedFiles[0], downloadedFiles[1]].filter(Boolean),
    },
    {
      userId: u(1),
      content: '⛰️ Ascension du Jebel Chambi hier ! 1544m d\'altitude, le point culminant de la Tunisie. La vue depuis le sommet est tout simplement spectaculaire. 4h de montée, mais chaque pas valait la peine 🥾💪',
      images: [downloadedFiles[2]].filter(Boolean),
    },
    {
      userId: u(2),
      content: '🌅 Lever de soleil au lac de Bizerte ce matin. Un calme absolu, le reflet de l\'aube sur l\'eau, juste nous et la nature. Ces moments-là rappellent pourquoi on aime tant sortir des villes 🚣‍♂️',
      images: [downloadedFiles[3], downloadedFiles[4]].filter(Boolean),
    },
    {
      userId: u(0),
      content: '🔥 Soirée autour du feu de camp avec toute l\'équipe ! Marshmallows grillés, guitare acoustique, histoires de randonnées... C\'est ça l\'esprit Campy Outdoor. Prochaine sortie dans 2 semaines, qui est partant ? 🎸🍡',
      images: [downloadedFiles[5]].filter(Boolean),
    },
    {
      userId: u(3 % users.length),
      content: '🌊 Kayak sur l\'oued Mellegue ! Une aventure de 3h sur des eaux calmes entre des falaises magnifiques. La faune locale nous a accompagnés tout au long du parcours. La nature tunisienne cache de vrais trésors ! 🦅🐢',
      images: [downloadedFiles[6], downloadedFiles[7]].filter(Boolean),
    },
    {
      userId: u(1),
      content: '🌿 Cueillette de plantes aromatiques dans les collines de Zaghouan avec notre guide botaniste. Romarin sauvage, thym, lavande... On a appris à préparer des tisanes et des remèdes naturels. Une expérience unique entre culture et nature ! 🌸',
      images: [downloadedFiles[2], downloadedFiles[0]].filter(Boolean),
    },
  ];

  console.log('📝 Inserting posts...\n');
  let insertedCount = 0;

  for (const post of posts) {
    const [res] = await pool.query(
      'INSERT INTO posts (user_id, content) VALUES (?, ?)',
      [post.userId, post.content]
    );
    const postId = res.insertId;

    for (const img of post.images) {
      await pool.query(
        'INSERT INTO post_media (post_id, media_url, media_type) VALUES (?, ?, ?)',
        [postId, `/uploads/${img.filename}`, 'image']
      );
    }

    const [userRow] = await pool.query('SELECT nom FROM users WHERE id = ?', [post.userId]);
    console.log(`  ✅ Post #${postId} by ${userRow[0]?.nom || '?'} — ${post.images.length} image(s)`);
    insertedCount++;
  }

  // 4. Add some reactions and comments to the new posts
  const [allPosts] = await pool.query('SELECT id FROM posts ORDER BY id DESC LIMIT 6');
  const reactions = ['like', 'love', 'haha', 'wow', 'sad'];

  for (let i = 0; i < allPosts.length && i < users.length; i++) {
    const postId = allPosts[i].id;
    const reactorId = users[(i + 1) % users.length].id;
    const reaction = reactions[i % reactions.length];
    await pool.query(
      'INSERT IGNORE INTO post_reactions (post_id, user_id, reaction_type) VALUES (?, ?, ?)',
      [postId, reactorId, reaction]
    ).catch(() => {});
  }

  // Add sample comments
  if (allPosts.length > 0) {
    const comments = [
      'Magnifique ! J\'adorerais y aller 😍',
      'Superbe aventure ! La prochaine fois comptez sur moi 🙋‍♂️',
      'Ces photos sont incroyables, quelle nature !',
      'On y retourne quand ? J\'ai adoré cette sortie ! 🌿',
    ];
    for (let i = 0; i < Math.min(allPosts.length, comments.length); i++) {
      const commenterIdx = (i + 2) % users.length;
      await pool.query(
        'INSERT INTO post_comments (post_id, user_id, content) VALUES (?, ?, ?)',
        [allPosts[i].id, users[commenterIdx].id, comments[i]]
      ).catch(() => {});
    }
  }

  console.log(`\n🎉 Done! Inserted ${insertedCount} posts with images, reactions and comments.`);
  const [count] = await pool.query('SELECT COUNT(*) as cnt FROM posts');
  console.log(`📊 Total posts in DB: ${count[0].cnt}`);
  process.exit(0);
}

seedPostsWithImages().catch((e) => {
  console.error('Error:', e);
  process.exit(1);
});
