package com.mxw.uifl.buddy
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.data.Int32List;
   import com.mxw.data.buddy.BuddyEntry;
   import com.mxw.data.buddy.BuddyEntryList;
   
   public class BuddyFactory
   {
      
      private static var _groupCount:int = 0;
      
      public function BuddyFactory()
      {
         super();
      }
      
      public static function set groupCount(param1:int) : void
      {
         _groupCount = param1;
      }
      
      public static function buddyEntryList2BuddyGroupList(param1:BuddyEntryList) : Array
      {
         var _loc3_:BuddyGroup = null;
         var _loc4_:BuddyMemeber = null;
         var _loc5_:int = 0;
         var _loc7_:BuddyEntry = null;
         var _loc2_:Array = new Array();
         var _loc6_:Boolean = false;
         groupCount = 0;
         for each(_loc7_ in param1)
         {
            if(_loc7_.name != API.dataCenter.stats.name)
            {
               _loc4_ = new BuddyMemeber();
               _loc4_.channelId = _loc7_.channelId;
               _loc4_.group = _loc7_.group;
               _loc4_.id = _loc7_.characterId;
               _loc4_.name = _loc7_.name;
               _loc4_.isOnline = _loc4_.channelId != -1;
               _loc4_.isBlock = !_loc7_.visible;
               _loc4_.jobID = _loc7_.jobId;
               _loc4_.level = _loc7_.charLevel;
               _loc4_.gender = _loc7_.gender;
               _loc4_.face = _loc7_.face;
               _loc5_ = getGroupIndexWithId(_loc2_,_loc4_.group);
               if(_loc5_ != -1)
               {
                  (_loc2_[_loc5_] as BuddyGroup).members.push(_loc4_);
               }
               else
               {
                  var _loc11_:int = int(groupCount + 1);
                  groupCount = _loc11_;
                  _loc3_ = new BuddyGroup(groupCount,_loc4_.group);
                  _loc3_.members.push(_loc4_);
                  _loc2_.push(_loc3_);
                  if(_loc3_.name == CN.FRIEND_UNDEFINED_GROUP)
                  {
                     _loc6_ = true;
                  }
               }
            }
         }
         if(!_loc6_)
         {
            _loc3_ = new BuddyGroup(groupCount,CN.FRIEND_UNDEFINED_GROUP);
            _loc2_.push(_loc3_);
         }
         return _loc2_;
      }
      
      public static function explainBuddyLastList(param1:BuddyEntryList) : Array
      {
         var _loc2_:BuddyMemeber = null;
         var _loc4_:BuddyEntry = null;
         var _loc3_:Array = new Array();
         for each(_loc4_ in param1)
         {
            if(_loc4_.name != API.dataCenter.stats.name)
            {
               _loc2_ = new BuddyMemeber();
               _loc2_.channelId = _loc4_.channelId;
               _loc2_.group = _loc4_.group;
               _loc2_.id = _loc4_.characterId;
               _loc2_.name = _loc4_.name;
               _loc2_.isOnline = _loc2_.channelId != -1;
               _loc2_.jobID = _loc4_.jobId;
               _loc2_.isBlock = !_loc4_.visible;
               _loc2_.level = _loc4_.charLevel;
               _loc2_.gender = _loc4_.gender;
               _loc2_.face = _loc4_.face;
               _loc3_.push(_loc2_);
            }
         }
         return _loc3_;
      }
      
      public static function explainBuddyList(param1:BuddyEntryList) : BuddyListData
      {
         var _loc3_:BuddyMemeber = null;
         var _loc5_:BuddyEntry = null;
         var _loc2_:BuddyListData = new BuddyListData();
         var _loc4_:Array = new Array();
         for each(_loc5_ in param1)
         {
            if(_loc5_.name != API.dataCenter.stats.name)
            {
               _loc3_ = new BuddyMemeber();
               _loc3_.channelId = _loc5_.channelId;
               _loc3_.group = _loc5_.group;
               _loc3_.id = _loc5_.characterId;
               _loc3_.name = _loc5_.name;
               _loc3_.isOnline = _loc3_.channelId != -1;
               _loc3_.jobID = _loc5_.jobId;
               _loc3_.isBlock = !_loc5_.visible;
               _loc3_.level = _loc5_.charLevel;
               _loc3_.gender = _loc5_.gender;
               _loc3_.face = _loc5_.face;
               _loc4_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      public static function getGroupMemberIds(param1:String) : Int32List
      {
         var _loc3_:BuddyGroup = null;
         var _loc4_:BuddyMemeber = null;
         var _loc2_:Array = API.dataCenter.friendGroupList;
         var _loc5_:Int32List = new Int32List();
         if(_loc2_)
         {
            for each(_loc3_ in _loc2_)
            {
               if(_loc3_.name == param1)
               {
                  for each(_loc4_ in _loc3_.members)
                  {
                     _loc5_.push(_loc4_.id);
                  }
                  _loc5_.push(API.dataCenter.stats.id);
                  return _loc5_;
               }
            }
            return null;
         }
         return null;
      }
      
      public static function explainBuddyBlackList(param1:BuddyEntryList) : Array
      {
         var _loc2_:BuddyMemeber = null;
         var _loc4_:BuddyEntry = null;
         var _loc3_:Array = new Array();
         for each(_loc4_ in param1)
         {
            if(_loc4_.name != API.dataCenter.stats.name)
            {
               _loc2_ = new BuddyMemeber();
               _loc2_.channelId = _loc4_.channelId;
               _loc2_.group = _loc4_.group;
               _loc2_.id = _loc4_.characterId;
               _loc2_.name = _loc4_.name;
               _loc2_.isOnline = _loc2_.channelId != -1;
               _loc2_.jobID = _loc4_.jobId;
               _loc2_.isBlock = !_loc4_.visible;
               _loc2_.level = _loc4_.charLevel;
               _loc2_.gender = _loc4_.gender;
               _loc2_.face = _loc4_.face;
               _loc3_.push(_loc2_);
            }
         }
         return _loc3_;
      }
      
      public static function get groupCount() : int
      {
         return _groupCount;
      }
      
      private static function getGroupIndexWithId(param1:Array, param2:String) : int
      {
         var _loc3_:* = undefined;
         for(_loc3_ in param1)
         {
            if(param1[_loc3_]["name"] == param2)
            {
               return _loc3_;
            }
         }
         return -1;
      }
      
      public static function isInList(param1:String, param2:Array) : Boolean
      {
         var _loc3_:Object = null;
         for each(_loc3_ in param2)
         {
            if(param1 == _loc3_["name"])
            {
               return true;
            }
         }
         return false;
      }
   }
}

