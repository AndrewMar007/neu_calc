import 'package:flutter/material.dart';
import 'package:flutter_application_2/view/widgets/neumoprh_button.dart';
import 'package:flutter_application_2/view/widgets/neumorph_wrapper.dart';
import 'package:flutter_application_2/view/widgets/neumprh_text_field.dart';

List<String> buttonsList1 = ['1', '2', '3', '`/,'];
List<String> buttonList2 = ['4', '5', '6', 'X'];
List<String> buttonsList3 = ['7', '8', '9', '-'];
List<String> buttonsList4 = ['?', '0', ',', '+'];
List<String> buttonList5 = ['AC', '+_', '%', '='];

class NewWidget extends StatefulWidget {
  const NewWidget({super.key});

  @override
  State<NewWidget> createState() => _NewWidgetState();
}

class _NewWidgetState extends State<NewWidget> {
  void sumFunction(String value1, String value2) {
    final parsedValue1 = int.parse(value1);
    final paresdValue2 = int.parse(value2);
    setState(() {
      displayedValue = (parsedValue1 + paresdValue2).toString();
    });
  }

  String get displayText {
  if (sum == "sum") {
    return "$calcValue + $displayedValue";
  }
  return displayedValue;
}
  String sum = "";

  String calcValue = "";
  String displayedValue = "0";
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 211, 224, 255),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              NeumorphWrapper(
                height: size.height * 0.13,
                width: size.width * 0.9,
                child: Text('History'),
              ),
              SizedBox(height: size.height * 0.05),
              NeumorphTextField(
                height: size.height * 0.08,
                width: size.width * 0.9,
                text: displayText,
              ),
              SizedBox(height: size.height * 0.03),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: size.height * 0.11,
                    width: size.width * 0.9,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: buttonList5.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: NeumoprhButton(
                          widget: Text(
                            buttonList5[index],
                            style: TextStyle(fontSize: 20),
                          ),
                          onPressed: () {
                            switch (index) {
                              case 3:
                                if (sum == "sum") {
                                  sumFunction(displayedValue, calcValue);
                                  setState(() {
                                    sum = "";
                                  });
                                }
                            }
                          },
                          height: size.height * 0.038,
                          width: size.width * 0.20,
                          backgroundColor: const Color.fromARGB(
                            255,
                            113,
                            132,
                            176,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: size.height * 0.11,
                    width: size.width * 0.9,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: buttonsList1.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: NeumoprhButton(
                          widget: Text(
                            buttonsList1[index],
                            style: TextStyle(fontSize: 20),
                          ),
                          onPressed: () {
                            switch (index) {
                              case 0:
                              
                                  if (displayedValue == "0") {
                                   setState(() {
                                      displayedValue = "1";
                                   });
                                  } else {
                                   setState(() {
                                      displayedValue = "${displayedValue}1";
                                   });
                                  }
                               
                            }
                          },
                          height: size.height * 0.038,
                          width: size.width * 0.20,
                          backgroundColor: const Color.fromARGB(
                            255,
                            113,
                            132,
                            176,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: size.height * 0.11,
                    width: size.width * 0.9,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: buttonList2.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: NeumoprhButton(
                          widget: Text(
                            buttonList2[index],
                            style: TextStyle(fontSize: 20),
                          ),
                          onPressed: () {},
                          height: size.height * 0.038,
                          width: size.width * 0.20,
                          backgroundColor: const Color.fromARGB(
                            255,
                            113,
                            132,
                            176,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: size.height * 0.11,
                    width: size.width * 0.9,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: buttonsList3.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: NeumoprhButton(
                          widget: Text(
                            buttonsList3[index],
                            style: TextStyle(fontSize: 20),
                          ),
                          onPressed: () {},
                          height: size.height * 0.038,
                          width: size.width * 0.20,
                          backgroundColor: const Color.fromARGB(
                            255,
                            113,
                            132,
                            176,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: size.height * 0.11,
                    width: size.width * 0.9,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: buttonsList4.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: NeumoprhButton(
                          widget: Text(
                            buttonsList4[index],
                            style: TextStyle(fontSize: 20),
                          ),
                          onPressed: () {
                            switch (index) {
                              case 3:
                                {
                                  setState(() {
                                    sum = "sum";
                                  calcValue = displayedValue;
                                  displayedValue = "";
                                  });
                                }
                            }
                          },
                          height: size.height * 0.038,
                          width: size.width * 0.20,
                          backgroundColor: const Color.fromARGB(
                            255,
                            113,
                            132,
                            176,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.03),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
