import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:sqliteproject1/data/local/DBHelper.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _MyHomePageState();
  }
}

class _MyHomePageState extends State<MyHomePage> {
  List<Map<String, dynamic>> allNotes = [];
  DBHelper? dbRef;

  TextEditingController titleController=TextEditingController();
  TextEditingController descController=TextEditingController();

  @override
  void initState() {
    super.initState();
    dbRef = DBHelper.getInstance();
    getNotes();
  }

  getNotes() async {
    allNotes = await dbRef!.getAllNotes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Notes')),
      body: allNotes.isNotEmpty
          ? ListView.builder(
              itemBuilder: (_, index) {
                return ListTile(
                  leading: Text("${index+1}"),
                  title: Text(allNotes[index][DBHelper.COLUMN_NOTE_TITLE]),
                  subtitle: Text(allNotes[index][DBHelper.COLUMN_NOTE_DESC]),
                  trailing: SizedBox(
                    width: 50,
                    child: Row(
                      children: [
                        InkWell(onTap: () {
                          print("Update fdbasdifhnbaosidjfinkaosdnfi");
                          titleController.text=(allNotes[index][DBHelper.COLUMN_NOTE_TITLE]);
                          descController.text=(allNotes[index][DBHelper.COLUMN_NOTE_DESC]);

                          showModalBottomSheet(
                              context: context,
                              builder: (context) {
                            return  getBottomSheetWidget(
                                isUpdate: true,
                                sno:allNotes[index][DBHelper.COLUMN_NOTE_SNO]
                            );
                          });

                        },child: Icon(Icons.edit)),
                        InkWell(onTap: () async{
                          var sno=allNotes[index][DBHelper.COLUMN_NOTE_SNO];
                          await dbRef!.deleteNote(sno);
                          getNotes();
                        },child: Icon(Icons.delete_outline,color: Colors.red,))
                      ],
                    ),
                  ),
                );
              },
              itemCount: allNotes.length,
            )
          : Center(child: Text("No Notes yet!!")),
      floatingActionButton: Builder(
        builder: (context) {
          return FloatingActionButton(
            onPressed: () {
              showBottomSheet(context: context, builder: (context) {
                titleController.clear();
                descController.clear();
                return getBottomSheetWidget(isUpdate:false);
              });
            },
            child: Icon(Icons.add),
          );
        }
      ),
    );
  }

  Widget getBottomSheetWidget({ bool isUpdate=false,int sno=0}){
    return Container(
      padding: EdgeInsets.all(11),
      width: double.infinity,
      child: Column(
        children: [
          Text(isUpdate ?"Update Note":"Add Note", style: TextStyle(fontSize: 25,fontWeight: FontWeight.bold)),
          SizedBox(height: 21,),
          TextField(
            controller: titleController,
            decoration:  InputDecoration(
                hint: Text('Title'),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11)
                )
            ),
          ),
          SizedBox(
            height: 12,
          ),
          TextField(
            controller: descController,
            maxLines: 4,
            decoration: InputDecoration(
                hint: Text("Description"),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11)
                ),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11)
                )
            ),
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: () async{
                  var mTitle=titleController.text;
                  var mDesc=descController.text;
                  if(mTitle.isNotEmpty && mDesc.isNotEmpty){
                    bool check=  isUpdate?await dbRef!.updateNote(title: titleController.text, desc: descController.text, sno: sno): await  dbRef!.addNote(mTitle: mTitle, mDesc: mDesc);
                    if(check){
                      getNotes();
                    }
                    Navigator.pop(context);
                  }else{
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please fill all the required blanks!!")));
                  }
                }, child: Text(isUpdate?"Update Note":"Add Note")),
              ),
              SizedBox(
                width: 11,
              ),
              Expanded(
                child: OutlinedButton(onPressed: () {
                  Navigator.pop(context);
                }, child: Text("Cancel")),
              )
            ],
          )
        ],
      ),
    );
  }
}