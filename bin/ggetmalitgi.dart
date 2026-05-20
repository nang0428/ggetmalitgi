import 'package:ggetmalitgi/ggetmalitgi.dart' as ggetmalitgi;
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:math';

void main(List<String> arguments) async {
  String clientId = "T8gC2bZDs8cMevNryLlT";
  String clientSecret = "ws0iawBuZM";

  List<String> commonChars = ["기", "사", "다", "리", "국", "물", "스", "트", "론", "가", "원", "업", "인", "학", "회", "정", "동","지", "자", "식","화", "성", "통", "구", "력", "방", "선", "제", "연", "표"];
  Random random = Random();

  List<String> usedwords = [];
  String previousword = "";
  String playerword = ""; 

  while(true) {
    if(previousword.isEmpty) {
      stdout.write("끝말잇기를 시작해주세요 :");
      playerword = stdin.readLineSync(encoding: utf8) ?? "";
      playerword = playerword.trim();
    }
    else {
      stdout.write("입력 :");
      playerword = stdin.readLineSync(encoding: utf8) ?? "";
      playerword = playerword.trim();
    }

    if (playerword.isEmpty || playerword.length < 2) {
      print("올바르지 않은 단어 / 패배");
      break;
    }

    if (previousword.isNotEmpty) {
      String ggetmal = previousword[previousword.length - 1];
      if (playerword[0] != ggetmal) {
        print("끝말로 시작하지 않음 / 패배");
        break;
      }
    }

    if (usedwords.contains(playerword)) {
      print("이미 사용된 단어 / 패배");
      break;
    }

    bool isplayerwordReal = false; 

    try {
      String playerUrl = "https://openapi.naver.com/v1/search/encyc.json?query=$playerword&display=1";

      var response = await http.get(Uri.parse(playerUrl), headers: {
        "X-Naver-Client-Id": clientId,
        "X-Naver-Client-Secret": clientSecret,
      });
      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);
        if ((data['total'] ?? 0) > 0) isplayerwordReal = true;
      }
    } catch (e) {
      isplayerwordReal = true;
    }

    if (!isplayerwordReal) {
      print("존재하지 않는 단어 / 패배");
      break;
    }

    usedwords.add(playerword);
    previousword = playerword;

    String ggetmal = previousword[previousword.length - 1];
    String computerword = "";

    int cnt = 0;
    int max_cnt = 10;
    bool isComputerSuccess = false;

    while(cnt < max_cnt) {
      cnt += 1;
      
      String randomchar = commonChars[random.nextInt(commonChars.length)];
      String resWord = ggetmal + randomchar;

      if (usedwords.contains(resWord))
        continue;

      try {
        String compUrl = "https://openapi.naver.com/v1/search/encyc.json?query=$resWord&display=1";

        var response = await http.get(Uri.parse(compUrl), headers: {
          "X-Naver-Client-Id": clientId,
          "X-Naver-Client-Secret": clientSecret,
        });

        if (response.statusCode == 200) {
          Map<String, dynamic> data = jsonDecode(response.body);
          int totalCount = data['total'] ?? 0;

          if (totalCount > 0) {
            computerword = resWord;
            isComputerSuccess = true;
            break;
          }
        }
      } catch (e) {
      }
      await Future.delayed(Duration(milliseconds: 50));
    }

    if (isComputerSuccess) {
      usedwords.add(computerword);
      previousword = computerword;
      stdout.write("$computerword\n");
    } else {
      print("승리");
      break;
    }
  }
}