import app from '~/app.js';
import { getPort } from '~/configs/server.config.js';

const server = app.listen(getPort(), function onServerStarted() {
  process.stdout.write(`SayRemind API chạy ở cổng ${getPort()}\n`);
});

function shutdownServer() {
  server.close(function onServerClosed() {
    process.exit(0);
  });
}

process.on('SIGTERM', shutdownServer);
process.on('SIGINT', shutdownServer);
