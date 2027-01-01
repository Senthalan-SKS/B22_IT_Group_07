import ListPage from '../common/ListPage';

class UsersPage extends ListPage {
  prefix = 'user';
  rowSelector = '#users-body tr[data-id]';
  keyColumn = 'Username';
  columns = {
    Username: '.user-username', 'Full Name': '.user-fullname', Email: '.user-email',
    'Registered Date': '.user-registered', Status: '.user-status .badge',
  };
  filters = { Status: 'user-status-filter' };
}

export default new UsersPage();
