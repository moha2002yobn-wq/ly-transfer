final List<Map<String, dynamic>> mockUsers = [
  {
    'id': 'u1',
    'name': 'Mohamed Yousef',
    'username': 'mohamed',
    'password': '123456',
    'balance': 12500,
    'accountNumber': '1009111233311112',
  },
  {
    'id': 'u2',
    'name': 'Sara Ahmed',
    'username': 'sara',
    'password': '654321',
    'balance': 3200.5,
    'accountNumber': '1009111233311113',
  },
];

final List<Map<String, dynamic>> mockRecipients = [
  {
    'name': 'Ali Ben Salah',
    'iban': 'LY83002048000020100120361',
    'type': 'person',
  },
  {'name': 'Ahmed Ali', 'iban': 'LY10002048000020100120401', 'type': 'person'},
  {
    'name': 'Fatima Omar',
    'iban': 'LY10002048000020100120402',
    'type': 'person',
  },
  {'name': 'Mohamad', 'iban': 'LY10002048000020100120403', 'type': 'person'},
  {'name': 'Malik', 'iban': 'LY10002048000020100120404', 'type': 'person'},
  {'name': 'Waleed', 'iban': 'LY10002048000020100120405', 'type': 'person'},
  {'name': 'Hatim', 'iban': 'LY10002048000020100120406', 'type': 'person'},
  {'name': 'Sajid', 'iban': 'LY10002048000020100120407', 'type': 'person'},
  {
    'name': 'Al Noor Trading',
    'iban': 'LY10002048000020100120501',
    'type': 'company',
  },
  {
    'name': 'Sahara Tech',
    'iban': 'LY10002048000020100120502',
    'type': 'company',
  },
];

final List<Map<String, dynamic>> mockBeneficiaries = [
  {'name': 'Ahmed Ali', 'iban': 'LY10002048000020100120401', 'type': 'person'},
  {
    'name': 'Fatima Omar',
    'iban': 'LY10002048000020100120402',
    'type': 'person',
  },
  {'name': 'Mohamad', 'iban': 'LY10002048000020100120403', 'type': 'person'},
  {'name': 'Malik', 'iban': 'LY10002048000020100120404', 'type': 'person'},
  {'name': 'Waleed', 'iban': 'LY10002048000020100120405', 'type': 'person'},
  {'name': 'Hatim', 'iban': 'LY10002048000020100120406', 'type': 'person'},
  {'name': 'Sajid', 'iban': 'LY10002048000020100120407', 'type': 'person'},
  {
    'name': 'Al Noor Trading',
    'iban': 'LY10002048000020100120501',
    'type': 'company',
  },
];

final List<Map<String, dynamic>> mockTransactions = [
  {
    'id': 't1',
    'recipientName': 'Ahmed Ali',
    'recipientIban': 'LY10002048000020100120401',
    'amount': 150,
    'note': 'Dinner',
    'date': '2026-12-15T18:20:00',
  },
  {
    'id': 't2',
    'recipientName': 'Al Noor Trading',
    'recipientIban': 'LY10002048000020100120501',
    'amount': 820.75,
    'note': null,
    'date': '2026-12-16T11:05:00',
  },
];
