import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../states/user_provider.dart';

class PaymentPage extends StatefulWidget {
  final String pageLable; // Оставил опечатку Lable как в коде на фото
  final int passed_amount;
  final String partnerNickname;

  const PaymentPage({
    super.key,
    required this.pageLable,
    required this.passed_amount,
    required this.partnerNickname,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late TextEditingController _amountController;
  late int _chosenAmount;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();

    if (widget.pageLable == "from_two_person_trade") {
      _chosenAmount = widget.passed_amount;
    } else {
      if (widget.pageLable == "from_info_page") {
        _chosenAmount = 0;
      } else {
        _chosenAmount = 0; // Защита от uninitialized ошибки
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDCD5EA),
      appBar: AppBar(title: const Text("Payment Ways")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(26),
        child: Column(
          children: [
            Text(
              "Paying \$USD ${_chosenAmount * 10} for $_chosenAmount Rick",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
            ),
            const SizedBox(height: 20),
            // Поле ввода суммы (показывается только если пришли со страницы инфо)
            (widget.pageLable == "from_info_page")
                ? Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "How many Rick-Coins are you want to buy?",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  prefixIcon: const Icon(Icons.add_shopping_cart),
                ),
                onChanged: (val) {
                  setState(() {
                    _chosenAmount = int.tryParse(val) ?? 0;
                  });
                },
              ),
            )
                : Container(),
            const SizedBox(height: 20),
            // Сетка выбора платежных систем
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 1.5,
              children: [
                _paymentCard(
                  context,
                  "VISA/MASTERCARD",
                  widget.partnerNickname,
                  Colors.red,
                  Icons.credit_card,
                ),
                _paymentCard(
                  context,
                  "PAYPAL CARD",
                  widget.partnerNickname,
                  Colors.blue,
                  Icons.account_balance_wallet,
                ),
                _paymentCard(context, "M-BANK CARD", widget.partnerNickname, Colors.green, Icons.account_balance),
                _paymentCard(context, "O-BANK CARD", widget.partnerNickname, Colors.orange, Icons.phone_android),
              ],
            ),
          ],
        ),
      ),
    );
  }


  // Виджет отдельной карточки оплаты
  Widget _paymentCard(
      BuildContext context,
      String nameBankCard,
      String partnerNickname,
      Color color,
      IconData icon,
      ) {
    return GestureDetector(
      onTap: () {
        if (_chosenAmount <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please enter an amount first!")),
          );
          return;
        }
        _showConfirmationDialog(context, nameBankCard, partnerNickname);
      },
      child: Card(
        color: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 40),
            Text(
              nameBankCard,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Диалог подтверждения
  void _showConfirmationDialog(
      BuildContext context,
      String nameBankCard,
      String partnerNickname,
      ) {
    final userProvider = context.read<UserProvider>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Transaction'),
        content: Text(
          "Confirming will withdraw: \n\n\$\$${_chosenAmount * 10} from your {$nameBankCard} wallet "
              "to buy ${_chosenAmount} Rickkoins from $partnerNickname.",
        ),
        actionsOverflowDirection: VerticalDirection.up,
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            child: const Text("PAY NOW"),
            onPressed: () async {
              try {
                // Предполагаемый вызов метода покупки
                await userProvider.acceptIndividualSell(_chosenAmount);
                if (context.mounted) {
                  Navigator.pop(context);
                  _showFinalSuccess(context, nameBankCard, partnerNickname);
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        "Transaction failed. Try again later. \nError: ${e.toString()}"),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  // Окно успешного завершения
  void _showFinalSuccess(
      BuildContext context,
      String nameBankCard,
      String partnerNickname,
      ) {
    String successMessage =
        "Transaction is successful!\n\nYour $nameBankCard-wallet has been withdrawn by USD \$${_chosenAmount * 10} "
        "to buy ${_chosenAmount} Rickkoins from $partnerNickname";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 60,
        ),
        content: Text(
          "$successMessage"
              "\n\nDate:\n${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context); // Возврат на главный экран после успеха
            },
          ),
        ],
      ),
    );
  }
}