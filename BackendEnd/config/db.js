const sql = require('mssql/msnodesqlv8');
require('dotenv').config();

const config = {
    connectionString: `Driver={SQL Server};Server=${process.env.DB_SERVER};Database=${process.env.DB_NAME};Trusted_Connection=yes;`
};

let pool;

async function getPool() {
    if (!pool) {
        pool = await sql.connect(config);
        console.log(' Connected to SQL Server!');
    }
    return pool;
}

module.exports = { getPool, sql };