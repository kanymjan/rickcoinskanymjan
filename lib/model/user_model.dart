class UserModel {
  String nickname;
  String email;
  String avatar;
  int coins;
  int buying;
  int sales;
  int individualBuy;
  int individualSell;
  String message;

  UserModel({
    required this.nickname,
    required this.email,
    this.avatar = "",
    this.coins = 0,
    this.buying = 0,
    this.sales = 0,
    this.individualBuy = 0,
    this.individualSell = 0,
    this.message = "Good Day",
  });

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      nickname: data['nickname'] ?? '',
      email: data['email'] ?? '',
      avatar: data['avatar'] ?? '',
      coins: data['coins'] ?? 0,
      buying: data['buying'] ?? 0,
      sales: data['sales'] ?? 0,
      individualBuy: data['individualBuy'] ?? 0,
      individualSell: data['individualSell'] ?? 0,
      message: data['message'] ?? '',
    );
  }
  Map<String, dynamic> toMap() => {
    "nickname": nickname,
    "email": email,
    "avatar": avatar,
    "coins": coins,
    "buying": buying,
    "sales": sales,
    "individualBuy": individualBuy,
    "individualSell": individualSell,
    "message": message,
  };

}