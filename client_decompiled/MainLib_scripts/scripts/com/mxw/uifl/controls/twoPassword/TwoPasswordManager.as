package com.mxw.uifl.controls.twoPassword
{
   public class TwoPasswordManager
   {
      
      public static var updateCount:int;
      
      public static var isSetPasswordType:int;
      
      public static var deleteCount:int;
      
      public static var maxChar_result:int = 40;
      
      public static var maxChars:int = 14;
      
      public static var minChars:int = 6;
      
      public static var mailRegExp:RegExp = /\w+([-+.]\w+)*@\w+([-.]\w+)*\.\w+([\.]\w+)*/;
      
      public static var qqRegExp:RegExp = /[1-9][0-9]{4,}/;
      
      public static var cnRegExp:RegExp = /[一-龥]/;
      
      public static var twoPassword:String = "";
      
      public static var mail_Text:String = "";
      
      public static var handset_Text:String = "";
      
      public static var qq_Text:String = "";
      
      public static var problem1:String = "";
      
      public static var result1:String = "";
      
      public static var problem2:String = "";
      
      public static var result2:String = "";
      
      public static var setPasswordPane3_Type1:int = 1;
      
      public static var setPasswordPane3_Type2:int = 2;
      
      public static var setPasswordPane3_Type3:int = 3;
      
      public static var setPasswordType_1:int = 0;
      
      public static var setPasswordType_2:int = 1;
      
      public static var setPasswordType_3:int = 2;
      
      public static var isunchainLook:Boolean = false;
      
      public function TwoPasswordManager()
      {
         super();
      }
   }
}

