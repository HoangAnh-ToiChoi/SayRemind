import 'dotenv/config';

import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
import morgan from 'morgan';

import { corsOrigin } from '~/configs/cors.config.js';
import { isTest } from '~/configs/server.config.js';
import { apiLimiter } from '~/middlewares/rateLimiter.js';
import responseController from '~/controllers/response.controller.js';
import errorHandleController from '~/controllers/errorHandle.controller.js';
import routes from '~/routes/index.js';

const app = express();

// Railway đứng sau proxy: cần để rate limit thấy IP thật của người dùng
app.set('trust proxy', 1);
app.use(responseController.attach);
app.use(helmet());
app.use(cors({ origin: corsOrigin }));
app.use(express.json({ limit: '1mb' }));
// Express 5: req.body là undefined khi request không có body
app.use((req, res, next) => {
  req.body ??= {};
  next();
});
if (!isTest()) app.use(morgan('combined'));

app.use('/api', apiLimiter, routes);

app.use(errorHandleController.notFound);
app.use(errorHandleController.handle);

export default app;
