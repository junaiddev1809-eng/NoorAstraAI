/** Simple in-memory store for demo profiles / readings (replace with DB later). */

const profiles = new Map();
const palmReadings = new Map();

module.exports = { profiles, palmReadings };
