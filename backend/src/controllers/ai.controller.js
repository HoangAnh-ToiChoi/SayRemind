import aiService from '~/services/ai.service.js';

class AiController {
  async command(req, res) {
    const data = await aiService.command(req.user.id, req.body);
    return res.success(data);
  }
}

export default new AiController();
