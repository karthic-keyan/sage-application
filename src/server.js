const http = require('http');

const PORT = process.env.PORT || 8080;
const APP_ENV = process.env.APP_ENV || 'unknown';

const server = http.createServer((req, res) => {
  if (req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'healthy', environment: APP_ENV }));
    return;
  }
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  res.end(`sage-application running in feature branch -3 \n`);
});

server.listen(PORT, () => {
  console.log(`Server listening on port ${PORT} in ${APP_ENV} mode`);
});
