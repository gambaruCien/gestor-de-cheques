class Payee {
  final int? id;
  final String name;

  Payee({this.id, required this.name});

  factory Payee.fromMap(Map<String, dynamic> map) {
    return Payee(
      id: map['id'],
      name: map['name'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class Bank {
  final int? id;
  final String name;

  Bank({this.id, required this.name});

  factory Bank.fromMap(Map<String, dynamic> map) {
    return Bank(
      id: map['id'],
      name: map['name'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }
}

enum CheckStatus { pending, paid, voided }

class Check {
  final int? id;
  final DateTime issuanceDate;
  final DateTime dueDate;
  final String bank;
  final double amount;
  final int payeeId;
  final CheckStatus status;

  Check({
    this.id,
    required this.issuanceDate,
    required this.dueDate,
    required this.bank,
    required this.amount,
    required this.payeeId,
    this.status = CheckStatus.pending,
  });

  factory Check.fromMap(Map<String, dynamic> map) {
    return Check(
      id: map['id'],
      issuanceDate: DateTime.fromMillisecondsSinceEpoch(map['issuanceDate']),
      dueDate: DateTime.fromMillisecondsSinceEpoch(map['dueDate']),
      bank: map['bank'],
      amount: map['amount'],
      payeeId: map['payeeId'],
      status: _statusFromString(map['status']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'issuanceDate': issuanceDate.millisecondsSinceEpoch,
      'dueDate': dueDate.millisecondsSinceEpoch,
      'bank': bank,
      'amount': amount,
      'payeeId': payeeId,
      'status': _stringFromStatus(status),
    };
  }

  static CheckStatus _statusFromString(String status) {
    switch (status) {
      case 'Pagado':
        return CheckStatus.paid;
      case 'Anulado':
        return CheckStatus.voided;
      default:
        return CheckStatus.pending;
    }
  }

  static String _stringFromStatus(CheckStatus status) {
    switch (status) {
      case CheckStatus.paid:
        return 'Pagado';
      case CheckStatus.voided:
        return 'Anulado';
      default:
        return 'Pendiente';
    }
  }
}
