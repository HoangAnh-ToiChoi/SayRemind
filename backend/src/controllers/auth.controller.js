import authService from '~/services/auth.service.js';

class AuthController {
  async google(req, res) {
    const data = await authService.loginWithGoogle(req.body.idToken);
    return res.success(data, 'Đăng nhập thành công');
  }

  async refresh(req, res) {
    const data = await authService.refresh(req.body.refreshToken);
    return res.success(data);
  }

  async logout(req, res) {
    await authService.logout(req.user.id, req.user.sid);
    return res.success(null, 'Đã đăng xuất');
  }

  async me(req, res) {
    const data = await authService.getMe(req.user.id);
    return res.success(data);
  }

  async deleteMe(req, res) {
    await authService.deleteMe(req.user.id);
    return res.success(null, 'Đã xóa tài khoản');
  }
}

export default new AuthController();
