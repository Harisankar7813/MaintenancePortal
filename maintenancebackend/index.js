
const express = require('express');
const axios = require('axios');
const bodyParser = require('body-parser');
const cors = require('cors');

const app = express();
const PORT = 3000; // Change if needed

// Middleware
app.use(cors());
app.use(bodyParser.json());

// =============================
// SAP OData Base Configuration
// =============================
const SAP_BASE_URL = 'http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/SAP/ZHS_MAINTENANCE_PORTAL_ODATA_SRV';

// Basic Auth (if required by your SAP system)
const SAP_USERNAME = 'K901674';
const SAP_PASSWORD = 'Harisankar18';

// =============================
// Employee Login API
// =============================
const xml2js = require('xml2js');

app.post('/mainlogin', async (req, res) => {
    try {
        const { Pernr, Password } = req.body;

        if (!Pernr || !Password) {
            return res.status(400).json({ error: 'Pernr and Password are required' });
        }

        const odataUrl = `${SAP_BASE_URL}/ZHS_MAINTENANCE_LOGINSet(Pernr='${Pernr}',Password='${Password}')`;

        const response = await axios.get(odataUrl, {
            auth: { username: SAP_USERNAME, password: SAP_PASSWORD },
            headers: {
                'Content-Type': 'application/xml',
                'Accept': 'application/xml'
            }
        });

        xml2js.parseString(response.data, { explicitArray: false }, (err, result) => {
            if (err) {
                console.error('Error parsing XML:', err);
                return res.status(500).json({ error: 'Failed to parse SAP response' });
            }

            try {
                let props = null;

                // Handle both single and feed responses
                if (result.feed && result.feed.entry && result.feed.entry.content) {
                    props = result.feed.entry.content['m:properties'];
                } else if (result.entry && result.entry.content) {
                    props = result.entry.content['m:properties'];
                }

                if (!props) {
                    console.error('SAP response has no properties:', result);
                    return res.status(404).json({ error: 'Login data not found' });
                }

                const loginData = {
                    Pernr: props['d:Pernr'],
                    Password: props['d:Password'],
                    Status: props['d:Status'],
                    Ename: props['d:Ename'],
                    Werks: props['d:Werks']
                };

                return res.json(loginData);
            } catch (e) {
                console.error('Error extracting login data:', e);
                return res.status(500).json({ error: 'Invalid SAP response structure' });
            }
        });
    } catch (error) {
        console.error('Error calling SAP OData:', error.message);
        return res.status(500).json({ error: 'Failed to fetch data from SAP' });
    }
});

// =============================
// Employee Profile API
// ============================= // Already required above, but safe to require again

app.post('/plantprofile', async (req, res) => {
    try {
        const { Werks } = req.body;

        if (!Werks) {
            return res.status(400).json({ error: 'Werks is required' });
        }

        const odataUrl = `${SAP_BASE_URL}/ZHS_MAINTENANCE_PLANTSet?$filter=Werks eq '${Werks}'`;

        const response = await axios.get(odataUrl, {
            auth: { username: SAP_USERNAME, password: SAP_PASSWORD },
            headers: {
                'Content-Type': 'application/xml',
                'Accept': 'application/xml'
            }
        });

        xml2js.parseString(response.data, { explicitArray: false }, (err, result) => {
            if (err) {
                console.error('Error parsing XML:', err);
                return res.status(500).json({ error: 'Failed to parse SAP response' });
            }
            try {
                // Handle both single and multiple entries
                let props = null;
                if (result.feed && result.feed.entry && result.feed.entry.content) {
                    props = result.feed.entry.content['m:properties'];
                } else if (result.entry && result.entry.content) {
                    props = result.entry.content['m:properties'];
                }
                if (!props) {
                    return res.status(404).json({ error: 'Plant not found' });
                }
                const plantData = {
                    Werks: props['d:Werks'],
                    Name1: props['d:Name1'],
                    Ort01: props['d:Ort01'],
                    Land1: props['d:Land1']
                };
                return res.json(plantData);
            } catch (e) {
                console.error('Error extracting plant data:', e);
                return res.status(500).json({ error: 'Invalid SAP response structure' });
            }
        });
    } catch (error) {
        console.error('Error fetching plant profile from SAP:', error.message);
        return res.status(500).json({ error: 'Failed to fetch plant profile data from SAP' });
    }
});

// =============================
// Maintenance Notifications API
// =============================
app.post('/notifications', async (req, res) => {
    try {
        const { Werks } = req.body;
        if (!Werks) {
            return res.status(400).json({ error: 'Werks is required' });
        }
        const odataUrl = `${SAP_BASE_URL}/ZHS_MAINTENANCE_NOTIFICATIONSet?$filter=Werks eq '${Werks}'`;
        const response = await axios.get(odataUrl, {
            auth: { username: SAP_USERNAME, password: SAP_PASSWORD },
            headers: {
                'Content-Type': 'application/xml',
                'Accept': 'application/xml'
            }
        });
        xml2js.parseString(response.data, { explicitArray: false }, (err, result) => {
            if (err) {
                console.error('Error parsing XML:', err);
                return res.status(500).json({ error: 'Failed to parse SAP response' });
            }
            try {
                let entries = [];
                if (result.feed && result.feed.entry) {
                    entries = Array.isArray(result.feed.entry) ? result.feed.entry : [result.feed.entry];
                } else if (result.entry) {
                    entries = [result.entry];
                }
                const notifications = entries.map(e => {
                    const props = e.content['m:properties'];
                    return {
                        Qmnum: props['d:Qmnum'], // Notification Number
                        Qmtxt: props['d:Qmtxt'], // Issue
                        Qmart: props['d:Qmart'], // Notification Type
                        Iwerk: props['d:Iwerk'], // Maintenance Planning Plant
                        Equnr: props['d:Equnr'], // Equipment Number
                        Priok: props['d:Priok'], // Priority
                        Swerk: props['d:Swerk'], // Maintenance Plant
                        Ausvn: props['d:Ausvn'], // Start of Malfunction (Date)
                        Mzeit: props['d:Mzeit'], // Time of Notification
                        Qmdat: props['d:Qmdat'], // Date of Notification
                        Inact: props['d:Inact'], // Indicator that maintenance item is inactive
                        SequI: props['d:SequI'], // Equipment data exists
                        Erdat: props['d:Erdat'], // Record Creation Date
                        Artpr: props['d:Artpr'], // Priority Type
                        Priokx: props['d:Priokx'], // Priority Text
                    };
                });
                return res.json(notifications);
            } catch (e) {
                console.error('Error extracting notification data:', e);
                return res.status(500).json({ error: 'Invalid SAP response structure' });
            }
        });
    } catch (error) {
        console.error('Error fetching notifications from SAP:', error.message);
        return res.status(500).json({ error: 'Failed to fetch notifications from SAP' });
    }
});

// =============================
// Maintenance Work Orders API
// =============================
app.post('/workorders', async (req, res) => {
    try {
        const { Werks } = req.body;
        if (!Werks) {
            return res.status(400).json({ error: 'Werks is required' });
        }
        const odataUrl = `${SAP_BASE_URL}/ZHS_MAINTENANCE_WOSet?$filter=Werks eq '${Werks}'`;
        const response = await axios.get(odataUrl, {
            auth: { username: SAP_USERNAME, password: SAP_PASSWORD },
            headers: {
                'Content-Type': 'application/xml',
                'Accept': 'application/xml'
            }
        });
        xml2js.parseString(response.data, { explicitArray: false }, (err, result) => {
            if (err) {
                console.error('Error parsing XML:', err);
                return res.status(500).json({ error: 'Failed to parse SAP response' });
            }
            try {
                let entries = [];
                if (result.feed && result.feed.entry) {
                    entries = Array.isArray(result.feed.entry) ? result.feed.entry : [result.feed.entry];
                } else if (result.entry) {
                    entries = [result.entry];
                }
                const workorders = entries.map(e => {
                    const props = e.content['m:properties'];
                    return {
                        Aufnr: props['d:Aufnr'], // Order Number
                        Auart: props['d:Auart'], // Sales Document Type
                        Objnr: props['d:Objnr'], // Object number (forecast)
                        Erdat: props['d:Erdat'], // Record Creation Date
                        Ktext: props['d:Ktext'], // General Name
                        Aufpl: props['d:Aufpl'], // Routing Number of Operations in the Order
                        Stat: props['d:Stat'],   // Object status
                        Txt30: props['d:Txt30'], // Individual Status of an Object
                        Spras: props['d:Spras'], // Language Key
                        Autyp: props['d:Autyp'], // Order category
                    };
                });
                return res.json(workorders);
            } catch (e) {
                console.error('Error extracting work order data:', e);
                return res.status(500).json({ error: 'Invalid SAP response structure' });
            }
        });
    } catch (error) {
        console.error('Error fetching work orders from SAP:', error.message);
        return res.status(500).json({ error: 'Failed to fetch work orders from SAP' });
    }
});

// =============================
// Start Server
// =============================
app.listen(PORT, () => {
    console.log(`Server running on http://localhost:${PORT}`);
});
