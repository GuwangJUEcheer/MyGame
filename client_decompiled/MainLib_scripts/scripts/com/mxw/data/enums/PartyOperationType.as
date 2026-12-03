package com.mxw.data.enums
{
   public final class PartyOperationType
   {
      
      public static const CREATE:int = 1;
      
      public static const LEAVE:int = 2;
      
      public static const ACCEPT_INVITATION:int = 3;
      
      public static const INVITE:int = 4;
      
      public static const EXPEL:int = 5;
      
      public static const CHANGE_LEADER:int = 6;
      
      public static const DISBAND:int = 7;
      
      public static const UPDATE_PARTY_NAME:int = 8;
      
      public static const QUERY_PARTY_INFO:int = 9;
      
      public static const QUERY_PARTY_ON_MAP:int = 10;
      
      public static const PARTYMEMBER_APPLICATION:int = 11;
      
      public static const ACCEPT_APPLICATION:int = 12;
      
      public function PartyOperationType()
      {
         super();
      }
   }
}

