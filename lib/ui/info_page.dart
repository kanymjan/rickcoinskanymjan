// import 'package:flutter/material.dart';
//
// class InfoPage extends StatefulWidget {
//   const InfoPage({super.key});
//
//   @override
//   State<InfoPage> createState() => _InfoPageState();
// }
//
// class _InfoPageState extends State<InfoPage> {
//   @override
//   Widget build(BuildContext context) {
//     return const Placeholder();
//   }
// }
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
