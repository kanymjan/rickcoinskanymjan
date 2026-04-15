class BtnCartoonModel {
  String url;
  String image;
  BtnCartoonModel({required this.url, required this.image});

  static List<BtnCartoonModel> getListCartoonModels() {
    List<BtnCartoonModel> mainListCartoon = [];

    mainListCartoon = [
      BtnCartoonModel(
        url: 'https://www.youtube.com/@NickelodeonCyrillic',
        image: 'assets/images/nickelodeon.png',
      ),
      BtnCartoonModel(
        url: 'https://www.boomerangtv.co.uk/videos',
        image: 'assets/images/boomerang.png',
      ),
      BtnCartoonModel(
        url: 'https://www.cartoonnetwork.co.uk/videos',
        image: 'assets/images/cartoon-network.png',
      ),
      BtnCartoonModel(
        url: 'https://www.youtube.com/watch?v=JgTbF05edtM',
        image: 'assets/images/img.png',
      ),
    ];

    return mainListCartoon;
  }

}
