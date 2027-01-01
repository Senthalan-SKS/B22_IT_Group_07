// Finds and deactivates client users for a test.
import { asAdmin } from '../common/ApiSession';
import { rememberId } from '../../../utils/scenarioData';

class UserApi {
  findUser(username) {
    return asAdmin('GET', () => `/api/admin/users?size=100&search=${username}`).then((page) => {
      const user = page.content.find((item) => item.username === username);
      if (user) rememberId('user', username, user.id);
      return user;
    });
  }

  deactivateUser(username) {
    return this.findUser(username).then((user) => asAdmin('PATCH', () => `/api/admin/users/${user.id}/deactivate`));
  }
}

export default new UserApi();
