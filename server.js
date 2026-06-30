const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(express.json());
app.use(express.static('public')); // para sa static files (HTML, CSS)

// In-memory storage (mawawala kapag nag-restart ang server)
let storedData = {};

// Homepage – kung may place at job sa query, mag-redirect agad sa Roblox
app.get('/', (req, res) => {
    const placeId = req.query.place;
    const jobId = req.query.job;

    if (placeId && jobId) {
        const robloxUrl = `https://www.roblox.com/games/${placeId}?gameInstanceId=${jobId}`;
        return res.redirect(robloxUrl);
    }

    // Kung walang parameters, ipakita ang HTML form
    res.sendFile(__dirname + '/public/index.html');
});

// API: I-save ang Job ID mula sa Roblox script
app.post('/api/save', (req, res) => {
    const { placeId, jobId, username, timestamp } = req.body;

    if (!placeId || !jobId) {
        return res.status(400).json({ error: 'Missing placeId or jobId' });
    }

    // I-save sa memory
    storedData[jobId] = {
        placeId: placeId,
        username: username || 'Unknown',
        timestamp: timestamp || new Date().toISOString()
    };

    const joinLink = `https://${req.get('host')}/?place=${placeId}&job=${jobId}`;

    res.json({
        success: true,
        joinLink: joinLink,
        message: 'Job ID saved successfully!'
    });
});

// API: Kunin ang lahat ng history
app.get('/api/history', (req, res) => {
    res.json(storedData);
});

// API: Kunin ang pinakabagong entry
app.get('/api/latest', (req, res) => {
    const keys = Object.keys(storedData);
    if (keys.length === 0) {
        return res.status(404).json({ error: 'No data available' });
    }
    const latestKey = keys[keys.length - 1];
    const data = storedData[latestKey];
    res.json({
        jobId: latestKey,
        placeId: data.placeId,
        username: data.username,
        timestamp: data.timestamp
    });
});

app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});
