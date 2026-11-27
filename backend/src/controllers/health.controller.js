class HealthController {
  check(req, res) {
    return res.success({ status: 'ok' });
  }
}

export default new HealthController();
