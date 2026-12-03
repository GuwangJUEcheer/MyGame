package com.mxw.uifl.quest.data
{
   import flash.events.EventDispatcher;
   import flash.utils.Dictionary;
   
   public class BasicQuestInfoData extends EventDispatcher
   {
      
      public var requestJobs:String = "";
      
      public var finishedLevels:Object;
      
      public var name:String = "";
      
      public var encourage:String = "";
      
      public var questId:int;
      
      public var difiiculty:int;
      
      public var parent:String = "";
      
      public var encouragEx:String = "";
      
      public var childStatus:int;
      
      public var npcs:Dictionary;
      
      public var encourageItems:Array = [];
      
      public var pets:Dictionary;
      
      public var requestLevel:int;
      
      public var charge:Object;
      
      public var questType:String = "";
      
      public var requireWithPic:String = "";
      
      public var items:Dictionary;
      
      public var endNpcId:int;
      
      public var merges:Dictionary;
      
      public var finishCount:int;
      
      public var encourageItemsEx:Array = [];
      
      public var richDegree:int;
      
      public var descNotAccepted:String = "";
      
      public var order:int;
      
      public var isLoaded:Boolean;
      
      public var descCompleted:String = "";
      
      public var kills:Dictionary;
      
      public var descAccepted:String = "";
      
      public var strengths:Dictionary;
      
      public var npcId:int;
      
      public var finishedTime:String = "";
      
      public var simpleEncourge:String = "";
      
      public var require:String = "";
      
      public var equips:Dictionary;
      
      public var totalOrder:int = 0;
      
      public var status:int;
      
      public var mobs:Dictionary;
      
      public var useItems:Dictionary;
      
      public var inlays:Dictionary;
      
      public var category:Object;
      
      public function BasicQuestInfoData()
      {
         super();
      }
      
      public function getQuestPoint() : Array
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:* = this.mobs;
         for each(_loc1_ in _loc13_)
         {
            _loc6_ = int(_loc1_["map"]);
            _loc7_ = int(_loc1_["id"]);
            return [2,_loc7_,_loc6_];
         }
         _loc12_ = 0;
         _loc13_ = this.items;
         for each(_loc2_ in _loc13_)
         {
            _loc8_ = int(_loc2_["npc"]);
            if(!_loc8_)
            {
               _loc6_ = int(_loc2_["map"]);
               _loc9_ = int(_loc2_["mob"]);
               if(_loc9_ == 0 && _loc6_ == 0)
               {
                  return null;
               }
               return [2,_loc9_,_loc6_];
            }
            return [3,_loc8_,0];
         }
         _loc12_ = 0;
         _loc13_ = this.equips;
         for each(_loc3_ in _loc13_)
         {
            _loc8_ = int(_loc3_["npc"]);
            if(!_loc8_)
            {
               _loc6_ = int(_loc3_["map"]);
               _loc9_ = int(_loc3_["mob"]);
               if(_loc9_ == 0 && _loc6_ == 0)
               {
                  return null;
               }
               return [2,_loc9_,_loc6_];
            }
            return [3,_loc8_,0];
         }
         for each(_loc4_ in this.npcs)
         {
            _loc8_ = int(_loc4_["id"]);
            if(_loc8_)
            {
               return [3,_loc8_,0];
            }
         }
         _loc12_ = 0;
         _loc13_ = this.pets;
         for each(_loc5_ in _loc13_)
         {
            _loc10_ = int(_loc5_["map"]);
            _loc11_ = int(_loc5_["mob"]);
            return [2,_loc11_,_loc10_];
         }
         return [3,this.endNpcId,0];
      }
   }
}

