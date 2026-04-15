// import 'package:flutter/material.dart';
//
// class OffertaPage extends StatefulWidget {
//   const OffertaPage({super.key});
//
//   @override
//   State<OffertaPage> createState() => _OffertaPageState();
// }
//
// class _OffertaPageState extends State<OffertaPage> {
//   @override
//   Widget build(BuildContext context) {
//     return const Placeholder();
//   }
// }
import 'package:flutter/material.dart';

import 'auth/registration_page.dart';

class OffertaPage extends StatefulWidget {
  @override
  _OffertaPageState createState() => _OffertaPageState();
}

class _OffertaPageState extends State<OffertaPage> {
  bool _isConfirmed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFE0DEDE),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Container(
          padding: EdgeInsets.all(16),
          color: Colors.white,
          child: Column(
            children: [
              Text(
                "Offerta of Rickcoins App\nATTENTION! \nPlease, accept after read carefully",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              SizedBox(height: 10),
              // // Full offerta
              Text(
                """LoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsum
                LoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsum
                LoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsum
                LoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsum
                LoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsum
                LoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsumLoremIpsum""",
              ),
              SizedBox(height: 20),
              // // Confirmation Row
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "I have read and confirm",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    iconSize: 50,
                    icon: Icon(
                      Icons.check_circle,
                      color: _isConfirmed ? Colors.green : Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _isConfirmed = !_isConfirmed;
                      });
                    },
                  ),
                ],
              ),
              SizedBox(height: 20),
              // // Registration Logic Gate
              if (_isConfirmed)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RegistrationPage(),
                      ),
                    );
                  },
                  child: Text(
                    '',
                    style: TextStyle(color: Colors.white),
                  ),
                )
              else
              // // The "Blob" button equivalent
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "SignUp",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
