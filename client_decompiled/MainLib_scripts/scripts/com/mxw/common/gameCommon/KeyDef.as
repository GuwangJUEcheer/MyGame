package com.mxw.common.gameCommon
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import flash.ui.Keyboard;
   import flash.utils.Dictionary;
   
   public class KeyDef
   {
      
      public static const NO_CODE:uint = 0;
      
      public static const PRINT_SCREEN:uint = 999;
      
      public static const GRAVE_ACCENT:uint = 192;
      
      public static const MINUS:uint = 189;
      
      public static const EQUALS:uint = 187;
      
      public static const SQUARE_BRACKETS_LEFT:uint = 219;
      
      public static const SQUARE_BRACKETS_RIGHT:uint = 221;
      
      public static const BACKSLASH:uint = 220;
      
      public static const SEMICOLON:uint = 186;
      
      public static const APOSTROPHE:uint = 222;
      
      public static const COMMA:uint = 188;
      
      public static const FULL_STOP:uint = 190;
      
      public static const ALT:uint = 18;
      
      public static const A:uint = 65;
      
      public static const B:uint = 66;
      
      public static const C:uint = 67;
      
      public static const D:uint = 68;
      
      public static const E:uint = 69;
      
      public static const F:uint = 70;
      
      public static const G:uint = 71;
      
      public static const H:uint = 72;
      
      public static const I:uint = 73;
      
      public static const J:uint = 74;
      
      public static const K:uint = 75;
      
      public static const L:uint = 76;
      
      public static const M:uint = 77;
      
      public static const N:uint = 78;
      
      public static const O:uint = 79;
      
      public static const P:uint = 80;
      
      public static const Q:uint = 81;
      
      public static const R:uint = 82;
      
      public static const S:uint = 83;
      
      public static const T:uint = 84;
      
      public static const U:uint = 85;
      
      public static const V:uint = 86;
      
      public static const W:uint = 87;
      
      public static const X:uint = 88;
      
      public static const Y:uint = 89;
      
      public static const Z:uint = 90;
      
      public static const KEY_TYPE_NO:int = 0;
      
      public static const KEY_TYPE_SKILL:int = 1;
      
      public static const KEY_TYPE_CONSUME:int = 2;
      
      public static const KEY_TYPE_UI:int = 4;
      
      public static const KEY_TYPE_ACTION:int = 5;
      
      public static const KEY_TYPE_FACE:int = 6;
      
      public static const KEY_TYPE_DIRECTION:int = 7;
      
      public static const KEY_TYPE_PET_SKILL:int = 8;
      
      public static const KEYBOARD_ACCEPT_TYPES:Array = [KEY_TYPE_SKILL,KEY_TYPE_CONSUME,KEY_TYPE_UI,KEY_TYPE_ACTION,KEY_TYPE_FACE,KEY_TYPE_DIRECTION];
      
      public static const BASE_SHORTCUT_KEYS_ACCEPT_TYPES:Array = [KEY_TYPE_UI,KEY_TYPE_ACTION,KEY_TYPE_FACE,KEY_TYPE_DIRECTION,KEY_TYPE_SKILL];
      
      public static const KEY_ID_0:int = 0;
      
      public static const KEY_ID_1:int = 1;
      
      public static const KEY_ID_2:int = 2;
      
      public static const KEY_ID_3:int = 3;
      
      public static const KEY_ID_4:int = 4;
      
      public static const KEY_ID_5:int = 5;
      
      public static const KEY_ID_6:int = 6;
      
      public static const KEY_ID_7:int = 7;
      
      public static const KEY_ID_8:int = 8;
      
      public static const KEY_ID_9:int = 9;
      
      public static const KEY_ID_10:int = 10;
      
      public static const KEY_ID_11:int = 11;
      
      public static const KEY_ID_12:int = 12;
      
      public static const KEY_ID_13:int = 13;
      
      public static const KEY_ID_14:int = 14;
      
      public static const KEY_ID_15:int = 15;
      
      public static const KEY_ID_16:int = 16;
      
      public static const KEY_ID_17:int = 17;
      
      public static const KEY_ID_18:int = 18;
      
      public static const KEY_ID_19:int = 19;
      
      public static const KEY_ID_20:int = 20;
      
      public static const KEY_ID_21:int = 21;
      
      public static const KEY_ID_22:int = 22;
      
      public static const KEY_ID_23:int = 23;
      
      public static const KEY_ID_24:int = 24;
      
      public static const KEY_ID_25:int = 25;
      
      public static const KEY_ID_26:int = 26;
      
      public static const KEY_ID_27:int = 27;
      
      public static const KEY_ID_28:int = 28;
      
      public static const KEY_ID_29:int = 29;
      
      public static const KEY_ID_30:int = 30;
      
      public static const KEY_ID_31:int = 31;
      
      public static const KEY_ID_32:int = 32;
      
      public static const KEY_ID_33:int = 33;
      
      public static const KEY_ID_34:int = 34;
      
      public static const KEY_ID_35:int = 35;
      
      public static const KEY_ID_36:int = 36;
      
      public static const KEY_ID_37:int = 37;
      
      public static const KEY_ID_38:int = 38;
      
      public static const KEY_ID_39:int = 39;
      
      public static const KEY_ID_40:int = 40;
      
      public static const KEY_ID_41:int = 41;
      
      public static const KEY_ID_42:int = 42;
      
      public static const KEY_ID_43:int = 43;
      
      public static const KEY_ID_44:int = 44;
      
      public static const KEY_ID_45:int = 45;
      
      public static const KEY_ID_46:int = 46;
      
      public static const KEY_ID_47:int = 47;
      
      public static const KEY_ID_48:int = 48;
      
      public static const KEY_ID_49:int = 49;
      
      public static const KEY_ID_50:int = 50;
      
      public static const KEY_ID_51:int = 51;
      
      public static const KEY_ID_52:int = 52;
      
      public static const KEY_ID_53:int = 53;
      
      public static const KEY_ID_54:int = 54;
      
      public static const KEY_ID_55:int = 55;
      
      public static const KEY_ID_56:int = 56;
      
      public static const KEY_ID_57:int = 57;
      
      public static const KEY_ID_58:int = 58;
      
      public static const KEY_ID_59:int = 59;
      
      public static const KEY_ID_60:int = 60;
      
      public static const KEY_ID_61:int = 61;
      
      public static const KEY_ID_62:int = 62;
      
      public static const KEY_ID_63:int = 63;
      
      public static const KEY_ID_64:int = 64;
      
      public static const KEY_ID_65:int = 65;
      
      public static const KEY_ID_66:int = 66;
      
      public static const KEY_ID_67:int = 67;
      
      public static const KEY_ID_68:int = 68;
      
      public static const KEY_ID_69:int = 69;
      
      public static const KEY_ID_70:int = 70;
      
      public static const KEY_ID_71:int = 71;
      
      public static const KEY_ID_72:int = 72;
      
      public static const KEY_ID_73:int = 73;
      
      public static const KEY_ID_74:int = 74;
      
      public static const KEY_ID_75:int = 75;
      
      public static const KEY_ID_76:int = 76;
      
      public static const KEY_ID_77:int = 77;
      
      public static const KEY_ID_78:int = 78;
      
      public static const KEY_ID_79:int = 79;
      
      public static const KEY_ID_80:int = 80;
      
      public static const KEY_ID_81:int = 81;
      
      public static const KEY_ID_82:int = 82;
      
      public static const KEY_ID_83:int = 83;
      
      public static const KEY_ID_84:int = 84;
      
      public static const KEY_ID_85:int = 85;
      
      public static const KEY_ID_86:int = 86;
      
      public static const KEY_ID_87:int = 87;
      
      public static const KEY_ID_88:int = 88;
      
      public static const KEY_ID_89:int = 89;
      
      public static const KEY_ID_90:int = 90;
      
      public static const KEY_ID_91:int = 91;
      
      public static const KEY_ID_92:int = 92;
      
      public static const KEY_ID_93:int = 93;
      
      public static const KEYBOARD_TEXTS:Array = ["esc","f1","f2","f3","f4","f5","f6","f7","f8","f9","f10","f11","f12","psc","slk","brk","graveAccent","num1","num2","num3","num4","num5","num6","num7","num8","num9","num0","minus","equals","bksp","tab","q","w","e","r","t","y","u","i","o","p","squareBracketsLeft","squareBracketsRight","backslash","lock","a","s","d","f","g","h","j","k","l","semicolon","apostrophe","enter","shiftLeft","z","x","c","v","b","n","m","comma","fullStop","solidus","shiftRight","ctrlLeft","window","altLeft","space","altRight","menu","ctrlRight","ins","hm","pup","del","end","pdn","arrowUp","arrowLeft","arrowDown","arrowRight"];
      
      public static const KEYBOARD_BTNS:Array = [{
         "keyId":KEY_ID_0,
         "name":"ESC",
         "keyCode":Keyboard.ESCAPE,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_59,
         "name":"F1",
         "keyCode":Keyboard.F1,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_60,
         "name":"F2",
         "keyCode":Keyboard.F2,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_61,
         "name":"F3",
         "keyCode":Keyboard.F3,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_62,
         "name":"F4",
         "keyCode":Keyboard.F4,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_63,
         "name":"F5",
         "keyCode":Keyboard.F5,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_64,
         "name":"F6",
         "keyCode":Keyboard.F6,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_65,
         "name":"F7",
         "keyCode":Keyboard.F7,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_66,
         "name":"F8",
         "keyCode":Keyboard.F8,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_67,
         "name":"F9",
         "keyCode":Keyboard.F9,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_68,
         "name":"F10",
         "keyCode":Keyboard.F10,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_87,
         "name":"F11",
         "keyCode":Keyboard.F11,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_88,
         "name":"F12",
         "keyCode":Keyboard.F12,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_0,
         "name":"Psc",
         "keyCode":PRINT_SCREEN,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_0,
         "name":"Slk",
         "keyCode":0,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_0,
         "name":"Brk",
         "keyCode":0,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_41,
         "name":"`",
         "keyCode":GRAVE_ACCENT,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_2,
         "name":"1",
         "keyCode":KeyCode.KEY_1,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_3,
         "name":"2",
         "keyCode":KeyCode.KEY_2,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_4,
         "name":"3",
         "keyCode":KeyCode.KEY_3,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_5,
         "name":"4",
         "keyCode":KeyCode.KEY_4,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_6,
         "name":"5",
         "keyCode":KeyCode.KEY_5,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_7,
         "name":"6",
         "keyCode":KeyCode.KEY_6,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_8,
         "name":"7",
         "keyCode":KeyCode.KEY_7,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_9,
         "name":"8",
         "keyCode":KeyCode.KEY_8,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_10,
         "name":"9",
         "keyCode":KeyCode.KEY_9,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_11,
         "name":"0",
         "keyCode":KeyCode.KEY_0,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_12,
         "name":"-",
         "keyCode":MINUS,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_13,
         "name":"=",
         "keyCode":EQUALS,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_14,
         "name":"Bksp",
         "keyCode":0,
         "width":50,
         "canSet":false
      },{
         "keyId":KEY_ID_15,
         "name":"Tab",
         "keyCode":Keyboard.TAB,
         "width":50,
         "canSet":true
      },{
         "keyId":KEY_ID_16,
         "name":"Q",
         "keyCode":Q,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_17,
         "name":"W",
         "keyCode":W,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_18,
         "name":"E",
         "keyCode":E,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_19,
         "name":"R",
         "keyCode":R,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_20,
         "name":"T",
         "keyCode":T,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_21,
         "name":"Y",
         "keyCode":Y,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_22,
         "name":"U",
         "keyCode":U,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_23,
         "name":"I",
         "keyCode":I,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_24,
         "name":"O",
         "keyCode":O,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_25,
         "name":"P",
         "keyCode":P,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_26,
         "name":"[",
         "keyCode":SQUARE_BRACKETS_LEFT,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_27,
         "name":"]",
         "keyCode":SQUARE_BRACKETS_RIGHT,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_43,
         "name":"\\",
         "keyCode":BACKSLASH,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_0,
         "name":"Lock",
         "keyCode":0,
         "width":77,
         "canSet":false
      },{
         "keyId":KEY_ID_30,
         "name":"A",
         "keyCode":A,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_31,
         "name":"S",
         "keyCode":S,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_32,
         "name":"D",
         "keyCode":D,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_33,
         "name":"F",
         "keyCode":F,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_34,
         "name":"G",
         "keyCode":G,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_35,
         "name":"H",
         "keyCode":H,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_36,
         "name":"J",
         "keyCode":J,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_37,
         "name":"K",
         "keyCode":K,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_38,
         "name":"L",
         "keyCode":L,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_39,
         "name":";",
         "keyCode":SEMICOLON,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_40,
         "name":"\'",
         "keyCode":APOSTROPHE,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_0,
         "name":"Enter",
         "keyCode":0,
         "width":55,
         "canSet":false
      },{
         "keyId":KEY_ID_42,
         "name":"Shift",
         "keyCode":Keyboard.SHIFT,
         "width":87,
         "canSet":false
      },{
         "keyId":KEY_ID_44,
         "name":"Z",
         "keyCode":Z,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_45,
         "name":"X",
         "keyCode":X,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_46,
         "name":"C",
         "keyCode":C,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_47,
         "name":"V",
         "keyCode":V,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_48,
         "name":"B",
         "keyCode":B,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_49,
         "name":"N",
         "keyCode":N,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_50,
         "name":"M",
         "keyCode":M,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_51,
         "name":",",
         "keyCode":COMMA,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_52,
         "name":".",
         "keyCode":FULL_STOP,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_0,
         "name":"/",
         "keyCode":0,
         "width":40,
         "canSet":false
      },{
         "keyId":KEY_ID_42,
         "name":"Shift",
         "keyCode":Keyboard.SHIFT,
         "width":87,
         "canSet":false
      },{
         "keyId":KEY_ID_29,
         "name":"Ctrl",
         "keyCode":Keyboard.CONTROL,
         "width":60,
         "canSet":true
      },{
         "keyId":KEY_ID_0,
         "name":"-",
         "keyCode":0,
         "width":60,
         "canSet":false
      },{
         "keyId":KEY_ID_56,
         "name":"Alt",
         "keyCode":ALT,
         "width":60,
         "canSet":false
      },{
         "keyId":KEY_ID_57,
         "name":"Space",
         "keyCode":Keyboard.SPACE,
         "width":224,
         "canSet":true
      },{
         "keyId":KEY_ID_56,
         "name":"Alt",
         "keyCode":ALT,
         "width":60,
         "canSet":false
      },{
         "keyId":KEY_ID_0,
         "name":"-",
         "keyCode":0,
         "width":60,
         "canSet":false
      },{
         "keyId":KEY_ID_29,
         "name":"Ctrl",
         "keyCode":Keyboard.CONTROL,
         "width":60,
         "canSet":true
      },{
         "keyId":KEY_ID_82,
         "name":"Ins",
         "keyCode":Keyboard.INSERT,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_71,
         "name":"Hm",
         "keyCode":Keyboard.HOME,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_73,
         "name":"Pup",
         "keyCode":Keyboard.PAGE_UP,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_83,
         "name":"Del",
         "keyCode":Keyboard.DELETE,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_79,
         "name":"End",
         "keyCode":Keyboard.END,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_81,
         "name":"Pdn",
         "keyCode":Keyboard.PAGE_DOWN,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_90,
         "name":"∧",
         "keyCode":Keyboard.UP,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_91,
         "name":"＜",
         "keyCode":Keyboard.LEFT,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_92,
         "name":"∨",
         "keyCode":Keyboard.DOWN,
         "width":40,
         "canSet":true
      },{
         "keyId":KEY_ID_93,
         "name":"＞",
         "keyCode":Keyboard.RIGHT,
         "width":40,
         "canSet":true
      }];
      
      public static const BASE_SHORTCUT_KEYS:Array = [{
         "id":-1,
         "name":CN.KEYBOARD_SHORTCUT_KEY_ESC,
         "type":KEY_TYPE_NO,
         "defaultKeyId":KEY_ID_0,
         "position":-1
      },{
         "id":KEY_ID_2,
         "name":CN.KEYBOARD_SHORTCUT_KEY_CHAR,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_46,
         "position":0
      },{
         "id":KEY_ID_0,
         "name":CN.KEYBOARD_SHORTCUT_KEY_BAG,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_48,
         "position":1
      },{
         "id":KEY_ID_1,
         "name":CN.KEYBOARD_SHORTCUT_KEY_SKILL,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_47,
         "position":2
      },{
         "id":KEY_ID_23,
         "name":CN.KEYBOARD_SHORTCUT_KEY_PET,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_49,
         "position":3
      },{
         "id":KEY_ID_3,
         "name":CN.KEYBOARD_SHORTCUT_KEY_QUEST,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_16,
         "position":4
      },{
         "id":KEY_ID_8,
         "name":CN.KEYBOARD_SHORTCUT_KEY_TROOP,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_20,
         "position":5
      },{
         "id":KEY_ID_4,
         "name":CN.KEYBOARD_SHORTCUT_KEY_FRIEND,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_33,
         "position":6
      },{
         "id":KEY_ID_17,
         "name":CN.KEYBOARD_SHORTCUT_KEY_CONFRATERNITY,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_34,
         "position":7
      },{
         "id":KEY_ID_22,
         "name":CN.KEYBOARD_SHORTCUT_KEY_SHOP,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_24,
         "position":8
      },{
         "id":KEY_ID_9,
         "name":CN.KEYBOARD_SHORTCUT_KEY_SYSTEM_CONFIG,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_31,
         "position":9
      },{
         "id":KEY_ID_5,
         "name":CN.KEYBOARD_SHORTCUT_KEY_MAP,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_50,
         "position":10
      },{
         "id":KEY_ID_6,
         "name":CN.KEYBOARD_SHORTCUT_KEY_HIDE_CHAR_PIC,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_18,
         "position":11
      },{
         "id":KEY_ID_7,
         "name":CN.KEYBOARD_SHORTCUT_KEY_HIDE_CHAR_NAME,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_23,
         "position":12
      },{
         "id":KEY_ID_10,
         "name":CN.KEYBOARD_SHORTCUT_KEY_MUSIC_SWITCH,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_21,
         "position":13
      },{
         "id":KEY_ID_12,
         "name":CN.KEYBOARD_SHORTCUT_KEY_BI_GUAN,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_30,
         "position":14
      },{
         "id":KEY_ID_13,
         "name":CN.KEYBOARD_SHORTCUT_KEY_GUA_JI,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_36,
         "position":15
      },{
         "id":KEY_ID_14,
         "name":CN.KEYBOARD_SHORTCUT_KEY_PAI_HANG,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_37,
         "position":16
      },{
         "id":KEY_ID_15,
         "name":CN.KEYBOARD_SHORTCUT_KEY_CHENG_JIU,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_32,
         "position":17
      },{
         "id":KEY_ID_16,
         "name":CN.KEYBOARD_SHORTCUT_CHAT_PANE_ZOOM,
         "type":KEY_TYPE_UI,
         "defaultKeyId":KEY_ID_19,
         "position":18
      },{
         "id":KEY_ID_51,
         "name":CN.KEYBOARD_SHORTCUT_KEY_CHANGE_ATTACK_TARGET,
         "type":KEY_TYPE_ACTION,
         "defaultKeyId":KEY_ID_41,
         "position":19
      },{
         "id":KEY_ID_50,
         "name":CN.KEYBOARD_SHORTCUT_KEY_PICK,
         "type":KEY_TYPE_ACTION,
         "defaultKeyId":KEY_ID_44,
         "position":20
      },{
         "id":KEY_ID_53,
         "name":CN.KEYBOARD_SHORTCUT_KEY_JUMP,
         "type":KEY_TYPE_ACTION,
         "defaultKeyId":KEY_ID_57,
         "position":21
      },{
         "id":KEY_ID_54,
         "name":CN.KEYBOARD_SHORTCUT_KEY_PRACTISE,
         "type":KEY_TYPE_ACTION,
         "defaultKeyId":KEY_ID_45,
         "position":22
      },{
         "id":KEY_ID_55,
         "name":CN.KEYBOARD_SHORTCUT_KEY_AUTO_GUA_JI,
         "type":KEY_TYPE_ACTION,
         "defaultKeyId":KEY_ID_35,
         "position":23
      },{
         "id":KEY_ID_56,
         "name":CN.KEYBOARD_SHORTCUT_KEY_TAKE_PET,
         "type":KEY_TYPE_ACTION,
         "defaultKeyId":KEY_ID_17,
         "position":24
      },{
         "id":KEY_ID_57,
         "name":LangUtil.get("KEYBOARD_SHORTCUT_KEY_PICK_FLAG"),
         "type":KEY_TYPE_ACTION,
         "defaultKeyId":KEY_ID_51,
         "position":30
      },{
         "id":KEY_ID_70,
         "name":CN.KEYBOARD_SHORTCUT_KEY_UP,
         "type":KEY_TYPE_DIRECTION,
         "defaultKeyId":KEY_ID_90,
         "position":25
      },{
         "id":KEY_ID_71,
         "name":CN.KEYBOARD_SHORTCUT_KEY_DOWN,
         "type":KEY_TYPE_DIRECTION,
         "defaultKeyId":KEY_ID_92,
         "position":26
      },{
         "id":KEY_ID_72,
         "name":CN.KEYBOARD_SHORTCUT_KEY_LEFT,
         "type":KEY_TYPE_DIRECTION,
         "defaultKeyId":KEY_ID_91,
         "position":27
      },{
         "id":KEY_ID_73,
         "name":CN.KEYBOARD_SHORTCUT_KEY_RIGHT,
         "type":KEY_TYPE_DIRECTION,
         "defaultKeyId":KEY_ID_93,
         "position":28
      },{
         "id":KEY_ID_0,
         "name":CN.KEYBOARD_SHORTCUT_KEY_ATK,
         "type":KEY_TYPE_SKILL,
         "defaultKeyId":KEY_ID_2,
         "position":29
      }];
      
      public static const MENU_SHORTCUT_KEYS:Array = [KEY_ID_2,KEY_ID_0,KEY_ID_1,KEY_ID_23,KEY_ID_3,KEY_ID_8,KEY_ID_4,KEY_ID_17,KEY_ID_22,KEY_ID_9];
      
      public static const SHORTCUT_COLUMN_PET_KEY:Array = [KEY_ID_2,KEY_ID_3,KEY_ID_4,KEY_ID_5,KEY_ID_6];
      
      public static const SHORTCUT_COLUMN_KEY:Array = [KEY_ID_2,KEY_ID_3,KEY_ID_4,KEY_ID_5,KEY_ID_6,KEY_ID_7,KEY_ID_8,KEY_ID_9,KEY_ID_10,KEY_ID_11];
      
      public static const MENU_PRACTISE_SHORTCUT_KEYS:Array = [KEY_ID_54,KEY_ID_56,KEY_ID_12,KEY_ID_55];
      
      public function KeyDef()
      {
         super();
      }
      
      public static function objToDict(param1:Object) : Dictionary
      {
         var _loc2_:Dictionary = null;
         var _loc3_:* = undefined;
         if(param1)
         {
            _loc2_ = new Dictionary();
            for(_loc3_ in param1)
            {
               _loc2_[_loc3_] = param1[_loc3_];
            }
            return _loc2_;
         }
         return null;
      }
      
      public static function dictToObj(param1:Dictionary) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:* = undefined;
         if(param1)
         {
            _loc2_ = {};
            for(_loc3_ in param1)
            {
               _loc2_[_loc3_] = param1[_loc3_];
            }
            return _loc2_;
         }
         return null;
      }
      
      public static function getShortcutKeyData(param1:Object) : Dictionary
      {
         var _loc3_:Object = null;
         var _loc2_:Dictionary = new Dictionary();
         for(_loc3_ in param1)
         {
            if(param1[_loc3_])
            {
               if(KeyDef.KEYBOARD_ACCEPT_TYPES.indexOf(param1[_loc3_].type) != -1 && _loc3_ != 0)
               {
                  if(KeyDef.SHORTCUT_COLUMN_KEY.indexOf(_loc3_) != -1)
                  {
                     _loc2_[_loc3_] = param1[_loc3_];
                  }
               }
            }
         }
         return _loc2_;
      }
   }
}

