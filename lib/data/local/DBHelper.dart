import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper{

  //singleton
  DBHelper._();//privatisation of constructor. i.e we can't create object of this class outside of this class

  static DBHelper getInstance(){//this will create single instance and it will return single object each time
    return DBHelper._();
  }

  static final String TABLE_NOTE="note";
  static final String COLUMN_NOTE_SNO="s_no";
  static final String COLUMN_NOTE_TITLE="title";
  static final String COLUMN_NOTE_DESC="desc";

  Database? myDb;

  //db open
  Future<Database> getDb() async{
    // if(myDb!=null){
    //   return myDb!;
    // }
    // myDb= await openDB();
    // return myDb!;

    // myDb ??= await openDB();
    // return myDb!;
    return myDb ??= await openDB();
  }


  Future<Database> openDB() async{
    Directory dirPath= await getApplicationDocumentsDirectory();

    String dbPath=join(dirPath.path,"noteDB.db");

    return await openDatabase(dbPath,onCreate: (db,version){
      //create tables in notes db
      db.execute("create table $TABLE_NOTE ( "
          "$COLUMN_NOTE_SNO integer primary key autoincrement,"
          " $COLUMN_NOTE_TITLE text,"
          "$COLUMN_NOTE_DESC text)"
      );

    },version: 1);
  }


  // all queries
  Future<bool> addNote({required String mTitle,required String mDesc}) async{
    var db=await getDb();
    int rowEffected= await db.insert(TABLE_NOTE, {
      COLUMN_NOTE_TITLE:mTitle,
      COLUMN_NOTE_DESC: mDesc
    });
    return rowEffected>0;
  }

  Future<List<Map<String,dynamic>>> getAllNotes() async{
    var db=await getDb();
    List<Map<String,dynamic>> mData=await db.query(TABLE_NOTE);
    return mData;
  }

  Future<bool> updateNote({required String title,required String desc,required int sno}) async{
    var db=await getDb();

    int rowsEffected= await db.update(TABLE_NOTE, {
      COLUMN_NOTE_TITLE: title,
      COLUMN_NOTE_DESC:desc
    },where: "$COLUMN_NOTE_SNO = ?" ,whereArgs: [sno]);
    return rowsEffected>0;
  }

  Future<bool> deleteNote(int sno) async{
    var db=await getDb();
    var a= await db.delete(TABLE_NOTE, where: "$COLUMN_NOTE_SNO = ?", whereArgs: [sno]);
    return a>0;
  }
}