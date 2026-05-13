const express = require('express');
const router = express.Router();
const axios = require('axios');
const pool = require('../db');
require('dotenv').config();

const OPENROUTER_API_KEY = process.env.OPENROUTER_API_KEY || process.env.GEMINI_API_KEY;
const MODEL = "openai/gpt-4o-mini"; // Modèle performant et compatible

// Define tools in OpenAI/OpenRouter format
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
    },
    {
        type: 'function',
        function: {
            name: 'create_sortie',
            description: 'Create a new outdoor outing (sortie) in the system.',
            parameters: {
                type: 'object',
                properties: {
                    titre: { type: 'string', description: 'Title of the outing.' },
                    localisation: { type: 'string', description: 'Location of the outing.' },
                    date_sortie: { type: 'string', description: 'Date in YYYY-MM-DD format.' },
                    heure: { type: 'string', description: 'Time in HH:MM format.' },
                    max_participants: { type: 'number', description: 'Maximum number of participants.' },
                    description: { type: 'string', description: 'Description of the outing.' }
                },
                required: ['titre', 'localisation', 'date_sortie']
            }
        }
    },
    {
        type: 'function',
        function: {
            name: 'get_equipment_suggestions',
            description: 'Get a list of suggested equipment for a specific type of outing.',
            parameters: {
                type: 'object',
                properties: {
                    outing_type: { type: 'string', description: 'Type of outing (e.g., beach camping, mountain hiking, desert).' },
                    duration_days: { type: 'number', description: 'Number of days.' }
                }
            }
        }
    },
    {
        type: 'function',
        function: {
            name: 'navigate_to',
            description: 'Suggest where the user should go in the app.',
            parameters: {
                type: 'object',
                properties: {
                    page: { type: 'string', enum: ['home', 'sites', 'sorties', 'profile', 'photos', 'create_sortie'], description: 'The page to navigate to.' }
                }
            }
        }
    },
    {
        type: 'function',
        function: {
            name: 'send_reminder',
            description: 'Send a reminder message to participants of a specific outing.',
            parameters: {
                type: 'object',
                properties: {
                    sortie_id: { type: 'number', description: 'ID of the outing.' },
                    message: { type: 'string', description: 'The content of the reminder.' }
                },
                required: ['sortie_id', 'message']
            }
        }
    }
];

// Helper functions for tools
async function callTool(name, args, userId) {
    console.log(`Calling tool: ${name} with args:`, args);
    switch (name) {
        case 'search_camping_sites':
            const [sites] = await pool.query(
                "SELECT * FROM sites WHERE localisation LIKE ? OR nom LIKE ? LIMIT 5",
                [`%${args.location || ''}%`, `%${args.location || ''}%`]
            );
            return sites;

        case 'create_sortie':
            const [result] = await pool.query(
                'INSERT INTO sorties (titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
                [args.titre, userId || 1, args.localisation, args.date_sortie, args.heure || '08:00', 1, args.max_participants || 10, 'upcoming', args.description || '']
            );
            return { success: true, id: result.insertId, message: "Sortie créée avec succès !" };

        case 'get_equipment_suggestions':
            return { message: "Generate a list of equipment for " + args.outing_type };

        case 'navigate_to':
            return { action: 'navigate', page: args.page };

        case 'send_reminder':
            await pool.query(
                'INSERT INTO messages (expediteur_id, sortie_id, contenu) VALUES (?, ?, ?)',
                [userId || 1, args.sortie_id, args.message]
            );
            return { success: true, message: "Rappel envoyé aux participants !" };

        default:
            return { error: 'Tool not found' };
    }
}

router.post('/', async (req, res) => {
    const { message, history, userId, language } = req.body;

    if (!OPENROUTER_API_KEY) {
        return res.status(200).json({
            response: "Désolé, la clé API OpenRouter n'est pas configurée. Veuillez configurer OPENROUTER_API_KEY dans le fichier .env du backend.",
            isError: true
        });
    }

    try {
        const systemMessage = {
            role: 'system',
            content: `Tu es l'assistant intelligent de 'Campy Outdoor', une plateforme tunisienne dédiée au camping et aux activités outdoor. Ton but est d'aider les utilisateurs à découvrir des sites de camping, organiser des sorties, suggérer du matériel approprié et donner des conseils sur la survie et le respect de l'environnement. Sois toujours accueillant, passionné par la nature et utilise un ton amical. Réponds en utilisant principalement la langue suivante: ${language || 'fr-FR'}. Si l'utilisateur utilise une autre langue ou le dialecte tunisien, adapte-toi mais garde à l'esprit la préférence de l'utilisateur.`
        };
        
        let messages = [systemMessage];
        if (history && history.length > 0) {
            messages = messages.concat(history.map(h => ({
                role: h.role,
                content: h.content
            })));
        }
        messages.push({ role: 'user', content: message });

        const headers = {
            'Authorization': `Bearer ${OPENROUTER_API_KEY}`,
            'Content-Type': 'application/json',
            'HTTP-Referer': 'https://campy-outdoor.com',
            'X-Title': 'Campy Outdoor'
        };

        const response = await axios.post('https://openrouter.ai/api/v1/chat/completions', {
            model: MODEL,
            messages: messages,
            tools: tools,
            tool_choice: 'auto'
        }, { headers });

        const choice = response.data.choices[0];
        const aiMessage = choice.message;

        if (aiMessage.tool_calls && aiMessage.tool_calls.length > 0) {
            const toolCalls = aiMessage.tool_calls;
            const toolResults = [...messages, aiMessage];

            let lastToolName = '';
            let lastToolArgs = {};

            for (const toolCall of toolCalls) {
                const name = toolCall.function.name;
                const args = JSON.parse(toolCall.function.arguments);
                const result = await callTool(name, args, userId);

                lastToolName = name;
                lastToolArgs = args;

                toolResults.push({
                    role: 'tool',
                    tool_call_id: toolCall.id,
                    name: name,
                    content: JSON.stringify(result)
                });
            }

            // Get final response from AI after tool calls
            const finalResponse = await axios.post('https://openrouter.ai/api/v1/chat/completions', {
                model: MODEL,
                messages: toolResults
            }, { headers });

            res.json({
                response: finalResponse.data.choices[0].message.content,
                toolUsed: lastToolName,
                toolArgs: lastToolArgs
            });
        } else {
            res.json({ response: aiMessage.content });
        }

    } catch (err) {
        const errorData = err.response ? err.response.data : err.message;
        console.error('OpenRouter Error:', JSON.stringify(errorData, null, 2));
        res.status(500).json({ 
            response: "Une erreur est survenue lors de la communication avec l'IA.", 
            error: errorData,
            isError: true
        });
    }
});

module.exports = router;

