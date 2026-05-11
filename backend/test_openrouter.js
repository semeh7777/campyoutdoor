const axios = require('axios');
require('dotenv').config({ path: './.env' });

const OPENROUTER_API_KEY = process.env.OPENROUTER_API_KEY || process.env.GEMINI_API_KEY;
const MODEL = "openai/gpt-4o-mini";

const tools = [
    {
        type: 'function',
        function: {
            name: 'search_camping_sites',
            description: 'Search for camping sites in the database based on location or name.',
            parameters: {
                type: 'object',
                properties: {
                    location: { type: 'string', description: 'The location to search for (e.g., Tunis, Bizerte).' },
                    query: { type: 'string', description: 'Additional search terms.' }
                }
            }
        }
    }
];

async function test() {
    console.log("Using API Key:", OPENROUTER_API_KEY ? "Found" : "Missing");
    try {
        const response = await axios.post('https://openrouter.ai/api/v1/chat/completions', {
            model: MODEL,
            messages: [{ role: 'user', content: 'Trouve moi des sites de camping à Tunis' }],
            tools: tools
        }, {
            headers: {
                'Authorization': `Bearer ${OPENROUTER_API_KEY}`,
                'Content-Type': 'application/json',
                'HTTP-Referer': 'https://campy-outdoor.com',
                'X-Title': 'Campy Outdoor'
            }
        });
        console.log("Success!");
        console.log("Response:", JSON.stringify(response.data.choices[0].message, null, 2));
    } catch (err) {
        console.error("Error:", err.response ? JSON.stringify(err.response.data) : err.message);
    }
}

test();
