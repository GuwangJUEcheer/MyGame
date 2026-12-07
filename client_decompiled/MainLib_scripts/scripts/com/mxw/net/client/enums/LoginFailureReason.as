package com.mxw.net.client.enums
{
   public final class LoginFailureReason
   {
      
      public static const LOGIN_OK:int = 0;
      
      public static const LOGIN_ACCOUNT_ERROR:int = 2;
      
      public static const LOGIN_ACCOUNT_BLOCKED:int = 3;
      
      public static const LOGIN_PASSWORD_WRONG:int = 4;
      
      public static const LOGIN_ACCOUNT_NOT_EXISTS:int = 5;
      
      public static const LOGIN_ACCOUNT_LOGGEDIN:int = 7;
      
      public static const LOGIN_SYSTEM_FULL:int = 11;
      
      public static const LOGIN_PARAMETER_ERROR:int = 12;
      
      public function LoginFailureReason()
      {
         super();
      }
   }
}

