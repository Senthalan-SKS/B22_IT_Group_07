// What a Client can do through the API: register, log in, buy and list purchases.
import { loginAs, sendOk, tokenFor } from '../common/ApiSession';
import { getClientCredentials } from '../../../utils/testData';
import { idOf, rememberId, scenario } from '../../../utils/scenarioData';

class ClientApi {
  register(username, password) {
    scenario.passwords[username] = password;
    return sendOk('POST', '/api/client/public/auth/register', {
      body: {
        fullName: `Client ${username}`.replace(/_/g, ' '),
        email: `${username}@example.com`,
        username,
        password,
        confirmPassword: password,
      },
    }).then((user) => rememberId('user', username, user.id));
  }

  /** Logs in the default client, or one registered earlier in the scenario. Returns the login data. */
  login(username) {
    return getClientCredentials().then((client) => {
      const password = username === client.username ? client.password : scenario.passwords[username];
      return loginAs('client', username, password);
    });
  }

  buy(plantName, quantity) {
    return tokenFor('client')
      .then((token) => sendOk('POST', '/api/client/purchases', {
        token, body: { plantId: idOf('plant', plantName), quantity: Number(quantity) },
      }))
      .then((purchase) => { rememberId('sale', plantName, purchase.id); return purchase; });
  }

  purchases() {
    return tokenFor('client')
      .then((token) => sendOk('GET', '/api/client/purchases?size=100', { token }))
      .then((page) => page.content);
  }
}

export default new ClientApi();
