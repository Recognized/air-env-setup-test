const http = require('node:http')
exports.server = http.createServer((req, res) => res.end('ok\n'))
if (require.main === module) exports.server.listen(process.env.PORT || 3000, '0.0.0.0')
