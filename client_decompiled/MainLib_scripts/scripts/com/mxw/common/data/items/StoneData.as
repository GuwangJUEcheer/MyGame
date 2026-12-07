package com.mxw.common.data.items
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.CharacterStats;
   
   public class StoneData extends ItemData
   {
      
      private static var ATTR_TYPE_NAMES:Array;
      
      private static const ATTR_TYPES:Array = ["atk","def","atkspeed","bsk","avd","maxhp"];
      
      public var gouyu_attribute:String = "";
      
      public var nextId:int;
      
      public var skillLevel:int;
      
      public var attributeDesc:String = "";
      
      public var skillId:int;
      
      public var stoneLevel:int;
      
      public function StoneData(param1:int)
      {
         super(param1);
      }
      
      override public function isFitMe(param1:int = 3) : Boolean
      {
         var _loc2_:CharacterStats = API.dataCenter.stats;
         if(_loc2_.level < reqLevel)
         {
            return false;
         }
         return true;
      }
      
      override protected function initVars() : void
      {
         ATTR_TYPE_NAMES = [CN.ITEM_ATTR_NAME_ATK,CN.ITEM_ATTR_NAME_DEF,CN.ITEM_ATTR_NAME_ATK_SPEED,CN.ITEM_ATTR_NAME_BSK,CN.ITEM_ATTR_NAME_AVD,CN.ITEM_ATTR_NAME_MAXHP];
         var _loc1_:String = CN.replaceString(LangUtil.get("CONSUMEDATA_SHIYONGDENGJI"),reqLevel);
         if(reqLevel > API.dataCenter.stats.level)
         {
            _loc1_ = "<font color=\"#ff0000\">" + _loc1_ + "</font>";
         }
         baseInfo = _loc1_ + "<br/>　<br/>　<br/>　";
         this.getAttributeDesc();
      }
      
      override protected function initObjects() : void
      {
         super.initObjects();
         wzItem = ObjectAccessor.getFromObject(wzBigObject,["inlay"]);
         this.nextId = wzItem.next;
         this.stoneLevel = wzItem.stoneLevel;
         if(ItemFactory.isItemAGouYu(id))
         {
            this.skillId = wzItem.skill;
            this.skillLevel = wzItem.level;
            this.gouyu_attribute = StringTool.getSkillString(this.skillId) + "+" + this.skillLevel + LangUtil.get("MTOOL_TIPITEM_CENG");
         }
         this.initVars();
      }
      
      private function getAttributeDesc() : void
      {
         var _loc1_:String = null;
         var _loc2_:int = 0;
         var _loc3_:String = null;
         if(ItemFactory.isItemAGouYu(id))
         {
            this.attributeDesc = "<font color=\"#00ff00\">" + StringTool.getSkillString(wzItem.skill) + "  +" + wzItem.level + LangUtil.get("MTOOL_TIPITEM_CENG") + "</font>";
         }
         else if(wzItem.type)
         {
            _loc1_ = wzItem.type;
            _loc2_ = ATTR_TYPES.indexOf(CN.trim(_loc1_));
            _loc3_ = "";
            if(_loc2_ != -1)
            {
               _loc3_ = ATTR_TYPE_NAMES[_loc2_];
            }
            this.attributeDesc = _loc3_ + "　+" + wzItem.value;
         }
         else
         {
            this.attributeDesc = "";
         }
      }
   }
}

