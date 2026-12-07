package com.mxw.uifl.buddy
{
   import com.mxw.uifl.utils.SortByGB2312;
   
   public class BuddyListData
   {
      
      private var _friendList:Object;
      
      public function BuddyListData()
      {
         super();
         this._friendList = {};
      }
      
      private function sortByDate(param1:Object, param2:Object) : int
      {
         var _loc3_:int = param1.contactTime ? int((param1.contactTime as Date).getTime()) : 0;
         var _loc4_:int = param2.contactTime ? int((param2.contactTime as Date).getTime()) : 0;
         if(_loc3_ > _loc4_)
         {
            return -1;
         }
         if(_loc3_ == _loc4_)
         {
            return 0;
         }
         return 1;
      }
      
      public function get blackListArr() : Array
      {
         var _loc5_:BuddyMemeber = null;
         var _loc1_:Array = this._friendList["entrylist"]["BANNED"];
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:Array = new Array();
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = this.parseMember(_loc1_[_loc4_]);
            _loc3_.push(_loc5_);
            _loc4_++;
         }
         return this.sortData(_loc3_);
      }
      
      public function updatePlayerDegree(param1:Object) : Boolean
      {
         var _loc5_:Object = null;
         var _loc2_:Array = this._friendList.entrylist[param1.friendType];
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = _loc2_[_loc4_];
            if(_loc5_.charId == param1.charId)
            {
               _loc2_.splice(_loc4_,1,param1);
               return false;
            }
            _loc4_++;
         }
         _loc2_.push(param1);
         this._friendList.entrylist[param1.friendType] = _loc2_;
         return true;
      }
      
      public function getNameFromID(param1:int) : String
      {
         var _loc2_:String = "";
         if(this._friendList["infolist"][param1])
         {
            _loc2_ = this._friendList["infolist"][param1].name;
         }
         return _loc2_;
      }
      
      public function get linkArr() : Array
      {
         var _loc5_:BuddyMemeber = null;
         var _loc1_:Array = this._friendList["entrylist"]["FRIEND"];
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:Array = new Array();
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = this.parseMember(_loc1_[_loc4_]);
            _loc3_.push(_loc5_);
            _loc4_++;
         }
         return this.sortData(_loc3_);
      }
      
      public function isFriend(param1:int) : Boolean
      {
         var _loc2_:Array = this._friendList["entrylist"]["FRIEND"];
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(_loc2_[_loc4_].charId == param1)
            {
               return true;
            }
            _loc4_++;
         }
         return false;
      }
      
      public function getOnLine() : Array
      {
         var _loc1_:Array = new Array();
         var _loc2_:Array = this.linkArr;
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(BuddyMemeber(_loc2_[_loc4_]).isOnline)
            {
               _loc1_.push(_loc2_[_loc4_]);
            }
            _loc4_++;
         }
         return _loc1_;
      }
      
      public function deletePlayer(param1:Object) : void
      {
         var _loc5_:Object = null;
         var _loc2_:Array = this._friendList.entrylist[param1.friendType];
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = _loc2_[_loc4_];
            if(_loc5_.charId == param1.charId)
            {
               _loc2_.splice(_loc4_,1);
               break;
            }
            _loc4_++;
         }
      }
      
      private function parseMember(param1:Object) : BuddyMemeber
      {
         var _loc2_:BuddyMemeber = new BuddyMemeber();
         var _loc3_:Object = this._friendList["infolist"][param1.charId];
         _loc2_.contactTime = param1.contactTime;
         _loc2_.degree = param1.degree;
         _loc2_.id = param1.charId;
         if(_loc3_ == null)
         {
            return _loc2_;
         }
         _loc2_.channelId = _loc3_.channelId;
         _loc2_.face = _loc3_.face;
         _loc2_.gender = _loc3_.gender;
         _loc2_.jobID = _loc3_.job;
         _loc2_.level = _loc3_.level;
         _loc2_.name = _loc3_.name;
         if(_loc3_.hasOwnProperty("isCouple"))
         {
            _loc2_.isCouple = _loc3_.isCouple;
         }
         if(_loc3_.hasOwnProperty("friendly"))
         {
            _loc2_.haoyoudu = _loc3_.friendly;
         }
         return _loc2_;
      }
      
      private function sortData(param1:Array) : Array
      {
         var _loc7_:BuddyMemeber = null;
         var _loc2_:Array = new Array();
         var _loc3_:int = int(param1.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc2_.push(BuddyMemeber(param1[_loc4_]).name);
            _loc4_++;
         }
         var _loc5_:Array = SortByGB2312.sort(_loc2_);
         _loc5_ = _loc5_.reverse();
         var _loc6_:int = 0;
         while(_loc6_ < param1.length)
         {
            _loc7_ = BuddyMemeber(param1[_loc6_]);
            _loc7_.nameIndex = _loc5_.indexOf(_loc7_.name);
            if(_loc7_.isOnline)
            {
               _loc7_.nameIndex += 10000000;
            }
            else
            {
               _loc7_.nameIndex += 1000000;
            }
            if(_loc7_.isPeiOu)
            {
               _loc7_.nameIndex += 10000000;
            }
            _loc6_++;
         }
         _loc5_ = param1.sortOn("nameIndex",Array.NUMERIC);
         return _loc5_.reverse();
      }
      
      public function updatePlayerInfo(param1:Object) : void
      {
         if(this._friendList.infolist)
         {
            this._friendList.infolist[param1.charId] = param1;
         }
      }
      
      public function get chouRenArr() : Array
      {
         var _loc5_:BuddyMemeber = null;
         var _loc1_:Array = this._friendList["entrylist"]["ENEMY"];
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:Array = new Array();
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = this.parseMember(_loc1_[_loc4_]);
            _loc3_.push(_loc5_);
            _loc4_++;
         }
         _loc3_.sortOn("degree",Array.NUMERIC | Array.DESCENDING);
         return _loc3_;
      }
      
      public function getIDfromName(param1:String) : int
      {
         var _loc3_:Object = null;
         var _loc2_:Object = this._friendList["infolist"];
         for each(_loc3_ in _loc2_)
         {
            if(_loc3_.name == param1)
            {
               return _loc3_.charId;
            }
         }
         return 0;
      }
      
      public function get lastLinkArr() : Array
      {
         var _loc5_:BuddyMemeber = null;
         var _loc1_:Array = this._friendList["entrylist"]["RECENT"];
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:Array = new Array();
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = this.parseMember(_loc1_[_loc4_]);
            _loc3_.push(_loc5_);
            _loc4_++;
         }
         _loc3_.sort(this.sortByDate);
         return _loc3_;
      }
      
      public function isCharacterINBlackList(param1:int) : Boolean
      {
         var _loc2_:int = int(this.blackListArr.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this.blackListArr[_loc3_].charId == param1)
            {
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      public function getCharInfo(param1:int) : Object
      {
         return this._friendList["infolist"][param1];
      }
      
      public function get friendList() : Object
      {
         return this._friendList;
      }
      
      public function addRecentMember(param1:int) : Boolean
      {
         var _loc2_:Object = new Object();
         _loc2_.charId = param1;
         _loc2_.degree = 1;
         _loc2_.contactTime = new Date();
         var _loc3_:Array = this._friendList["entrylist"]["RECENT"];
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            if(_loc3_[_loc5_].charId == param1)
            {
               return false;
            }
            _loc5_++;
         }
         _loc3_.push(_loc2_);
         return true;
      }
      
      public function set friendList(param1:Object) : void
      {
         if(param1)
         {
            this._friendList = param1;
         }
      }
   }
}

