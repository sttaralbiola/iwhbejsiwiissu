const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());
app.use(express.static('public'));

let storedData = {};

// Homepage - redirect sa roblox:// kung may place at job
app.get('/', (req, res) => {
    const placeId = req.query.place;
    const jobId = req.query.job;

    if (placeId && jobId) {
        // ✅ GAMITIN ANG roblox:// URI PARA MAG-OPEN ANG APP
        const robloxAppUrl = `roblox://placeId=${placeId}&gameInstanceId=${jobId}`;
        return res.redirect(robloxAppUrl);
    }

    res.sendFile(__dirname + '/public/index.html');
});

// API: I-save ang Job ID
app.post('/api/save', (req, res) => {
    const { placeId, jobId, username, timestamp } = req.body;

    if (!placeId || !jobId) {
        return res.status(400).json({ error: 'Missing placeId or jobId' });
    }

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

app.get('/api/history', (req, res) => {
    res.json(storedData);
});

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
