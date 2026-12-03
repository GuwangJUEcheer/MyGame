package com.mxw.uifl.buddy
{
   public dynamic class BuddyMemeber
   {
      
      public var gender:int = 1;
      
      public var isBlock:Boolean;
      
      public var level:int;
      
      public var nameIndex:int = 0;
      
      public var name:String;
      
      public var degree:int;
      
      public var contactTime:Date;
      
      public var isPeiOu:Boolean = false;
      
      public var type:int;
      
      public var group:String;
      
      public var id:int;
      
      public var isOnline:Boolean;
      
      public var jobID:int;
      
      public var haoyoudu:int;
      
      public var face:int = 0;
      
      private var _channelId:int;
      
      public function BuddyMemeber()
      {
         super();
      }
      
      public function set isCouple(param1:int) : void
      {
         this.isPeiOu = param1 == 1;
      }
      
      public function get channelId() : int
      {
         return this._channelId;
      }
      
      public function set channelId(param1:int) : void
      {
         this._channelId = param1;
         this.isOnline = this._channelId == -1 ? false : true;
      }
   }
}

