const getPort = () => Number(process.env.PORT) || 5000;
const isTest = () => process.env.NODE_ENV === 'test';

export { getPort, isTest };
