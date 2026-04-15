import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ricoins/states/local_user_provider.dart';

import '../components/two_trade_by.dart';
import '../components/two_trade_sale.dart';
import '../states/user_provider.dart';

class TwoPersonTradePage extends
StatefulWidget {
  final String nickname;
  final String uid;
  const TwoPersonTradePage({
    super.key,
    required this.nickname,
    required this.uid,
  });

  @override
  State<TwoPersonTradePage> createState() => _TwoPersonTradePageState();
}

class _TwoPersonTradePageState extends State<TwoPersonTradePage> {
  final TextEditingController _messageController = TextEditingController();
  int _mySellOffer = 0;
  int _myBuyOffer = 0;

  @override
  void dispose() {
    _messageController.dispose();
    final provider = Provider.of<UserProvider>(context, listen: false);
    provider.updateIndividualOffer(0, 0, "");
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFCEF2F8),
      appBar: AppBar(
        title: Text(
          'Trade with:  ${widget.nickname}',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream:
          FirebaseFirestore.instance
              .collection('user_persons')
              .doc(widget.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());

            var partnerData = snapshot.data!.data() as Map<String, dynamic>;

            final String currentUserId =
                FirebaseAuth.instance.currentUser?.uid ?? "";

            int partnerWantsToSell = 0;
            int partnerWantsToBuy = 0;

            if (partnerData['targetPartnerId'] == currentUserId) {
              partnerWantsToSell = partnerData['individualSell'] ?? 0;
              partnerWantsToBuy = partnerData['indivudualBuy'] ?? 0;
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    "MY PRIVATE PROPOSAL:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TwoTradeSale(
                    onAmountChanged: (val) {
                      _mySellOffer = val;
                      userProvider.updateIndividualOffer(
                        _myBuyOffer,
                        _mySellOffer,
                        widget.uid,
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  TwoTradeBy(
                    onAmountChanged: (val) {
                      _myBuyOffer = val;
                      userProvider.updateIndividualOffer(
                        _myBuyOffer,
                        _mySellOffer,
                        widget.uid,
                      );
                    },
                  ),
                  const Divider(
                    height: 50,
                    thickness: 10,
                    color: Colors.purple,
                  ),
                  const Text(
                    "PARTNER'S PRIVATE PROPOSAL:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  _buildPartnerOfferRow(
                    label: "Partner proposes to sell:",
                    amount: partnerWantsToSell,
                    color: Colors.purple,
                    onAccept: () => Navigator.pushNamed(
                      context,
                      '/payment',
                      arguments: {
                        'partnerUid': widget.uid,
                        'passed_amount': partnerWantsToSell,
                        'partnerNickname': widget.nickname,
                        'pageLable': 'from_two_person_trade',
                        'dealType': 'Partner wants to sell you RickCoins',
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}