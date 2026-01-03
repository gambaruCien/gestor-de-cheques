import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:retrograde_cosmic/models.dart';
import 'package:retrograde_cosmic/providers.dart';

class AddCheckScreen extends StatefulWidget {
  const AddCheckScreen({super.key});

  @override
  State<AddCheckScreen> createState() => _AddCheckScreenState();
}

class _AddCheckScreenState extends State<AddCheckScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Data
  String? _selectedBank;
  int? _selectedPayeeId;
  DateTime _issuanceDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));
  final _amountController = TextEditingController();

  // final List<String> _banks = [...]; // Removed in favor of dynamic provider

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isDueDate) async {
    final initialDate = isDueDate ? _dueDate : _issuanceDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isDueDate) {
          _dueDate = picked;
        } else {
          _issuanceDate = picked;
        }
      });
    }
  }

  void _saveCheck() {
    if (_formKey.currentState!.validate()) {
      if (_selectedPayeeId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Por favor, seleccione un proveedor')),
        );
        return;
      }
      
      final amount = double.parse(_amountController.text);
      
      final newCheck = Check(
        issuanceDate: _issuanceDate,
        dueDate: _dueDate,
        bank: _selectedBank!,
        amount: amount,
        payeeId: _selectedPayeeId!,
        status: CheckStatus.pending
      );

      Provider.of<AppProvider>(context, listen: false).addCheck(newCheck).then((_) {
        Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emitir Cheque')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Bank Dropdown
              Consumer<AppProvider>(
                builder: (context, provider, child) {
                  return DropdownButtonFormField<String>(
                    value: _selectedBank,
                    decoration: const InputDecoration(labelText: 'Banco'),
                    items: provider.banks.map((bank) {
                      return DropdownMenuItem(value: bank.name, child: Text(bank.name));
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedBank = val),
                    validator: (val) => val == null ? 'Requerido' : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              
              // Payee Dropdown
              Consumer<AppProvider>(
                 builder: (context, provider, child) {
                   return DropdownButtonFormField<int>(
                     value: _selectedPayeeId,
                     decoration: const InputDecoration(labelText: 'Proveedor'),
                     items: provider.payees.map((payee) {
                       return DropdownMenuItem(value: payee.id, child: Text(payee.name));
                     }).toList(),
                     onChanged: (val) => setState(() => _selectedPayeeId = val),
                     validator: (val) => val == null ? 'Requerido' : null,
                   );
                 },
              ),
              const SizedBox(height: 16),
              
              // Date Pickers
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: const Text('Fecha Emisión'),
                      subtitle: Text(DateFormat('dd/MM/yyyy').format(_issuanceDate)),
                      onTap: () => _selectDate(context, false),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      title: const Text('Fecha Vencimiento'),
                      subtitle: Text(DateFormat('dd/MM/yyyy').format(_dueDate)),
                      onTap: () => _selectDate(context, true),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Amount
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Monto'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Requerido';
                  if (double.tryParse(val) == null) return 'Monto inválido';
                  return null;
                },
              ),
              const SizedBox(height: 30),
              
              ElevatedButton(
                onPressed: _saveCheck,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Guardar Cheque'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
