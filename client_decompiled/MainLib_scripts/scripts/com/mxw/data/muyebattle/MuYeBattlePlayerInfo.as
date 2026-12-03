package com.mxw.data.muyebattle
{
   import flash.utils.ByteArray;
   
   public dynamic class MuYeBattlePlayerInfo
   {
      
      public var team:int;
      
      public var name:String;
      
      public var jifen:int;
      
      public var playerID:int;
      
      public var title:int;
      
      public function MuYeBattlePlayerInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.playerID = param1.readInt();
         this.name = param1.readUTF();
         this.jifen = param1.readInt();
         this.team = param1.readInt();
         this.title = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

