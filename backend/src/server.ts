import { app } from './app';
import { env } from './config/env';

app.listen(env.port, () => {
  console.log(`[blablacar-ru-api] Listening on http://localhost:${env.port}/api/v1/health`);
});
