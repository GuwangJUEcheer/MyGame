package com.mxw.uifl.buddy
{
   public class BuddyGroup
   {
      
      public var id:int;
      
      public var members:Array;
      
      public var name:String;
      
      public function BuddyGroup(param1:int, param2:String, param3:Array = null)
      {
         super();
         this.id = param1;
         this.name = param2;
         if(!param3)
         {
            this.members = new Array();
         }
         else
         {
            this.members = param3;
         }
      }
   }
}

