package com.mxw.uifl.quest.data
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.textParser.StructuredText;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemList;
   import com.mxw.data.quest.QuestStatusInfo;
   import com.mxw.uifl.quest.QuestDataManager;
   import flash.events.Event;
   import flash.utils.Dictionary;
   
   public class QuestInfoData extends BasicQuestInfoData
   {
      
      public static const DATA_COMPELETE:String = "compelete";
      
      public static const STATUS_NOT_ACCEPTED:int = 0;
      
      public static const STATUS_ACCEPTED:int = 1;
      
      public static const STATUS_COMPLETED:int = 2;
      
      public static const COLOR_ITEM:String = StructuredText.COLOR_ITEM;
      
      public static const COLOR_NPC:String = StructuredText.COLOR_NPC;
      
      public static const COLOR_MONSTER:String = StructuredText.COLOR_MONSTER;
      
      public static const COLOR_MAP:String = StructuredText.COLOR_MAP;
      
      public static const COLOR_COUNT:String = StructuredText.COLOR_COUNT_ABSENCE;
      
      public static const TRUNK_QUEST:String = "trunk";
      
      public static const BRANCH_QUEST:String = "branch";
      
      public static const DAILY_QUEST:String = "daily";
      
      public static const WEEKLY_QUEST:String = "weekly";
      
      public static const MONTHLY_QUEST:String = "monthly";
      
      public static const LOOP_QUEST:String = "loop";
      
      public static const HUODONG_QUEST:String = "huodong";
      
      public static const HUSONG_QUEST:String = "mixin";
      
      public static const BANGHUI_QUEST:String = "banghui";
      
      private var check:Object;
      
      private var act:Object;
      
      private var _callFunctions:Dictionary;
      
      private var actEx:Object;
      
      private var configure:Object;
      
      private var questInfo:Object;
      
      public var remainSeconds:int;
      
      public function QuestInfoData(param1:int)
      {
         super();
         this.questId = param1;
         this.status = STATUS_NOT_ACCEPTED;
         this.childStatus = STATUS_NOT_ACCEPTED;
         this.initObjects();
      }
      
      public static function getItemName(param1:int) : String
      {
         var _loc2_:String = null;
         return StringTool.getItemString(param1);
      }
      
      private function setEncourageEx() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc6_:Object = null;
         encouragEx = "";
         _loc1_ = ObjectAccessor.getFromObject(this.actEx,["exp"]);
         if(_loc1_)
         {
            encouragEx += "，" + CN.CHARACTOR_EXP + "+" + _loc1_;
         }
         _loc2_ = ObjectAccessor.getFromObject(this.actEx,["money"]);
         if(_loc2_)
         {
            encouragEx += "，" + CN.CHARACTOR_GOLD_COIN + "+" + _loc2_;
         }
         _loc3_ = ObjectAccessor.getFromObject(this.actEx,["zq"]);
         if(_loc3_)
         {
            encouragEx += "，" + LangUtil.get("CHARACTOR_BREATH") + "+" + _loc3_;
         }
         _loc4_ = ObjectAccessor.getFromObject(this.actEx,["cashBind"]);
         if(_loc4_)
         {
            encouragEx += "，" + LangUtil.get("DIANJUAN") + "+" + _loc4_;
         }
         encouragEx = encouragEx.substring(1,encouragEx.length);
         encourageItemsEx = new Array();
         var _loc5_:Object = ObjectAccessor.getFromObject(this.actEx,["item"]);
         if(_loc5_)
         {
            for each(_loc6_ in _loc5_)
            {
               if(!_loc6_.hasOwnProperty("job") || _loc6_.job == API.dataCenter.stats.job)
               {
                  encourageItemsEx.push(_loc6_);
               }
            }
         }
         _loc5_ = ObjectAccessor.getFromObject(this.actEx,["equip"]);
         if(_loc5_)
         {
            for each(_loc6_ in _loc5_)
            {
               if(!_loc6_.hasOwnProperty("job") || _loc6_.job == API.dataCenter.stats.job)
               {
                  encourageItemsEx.push(_loc6_);
               }
            }
         }
      }
      
      private function getName() : String
      {
         return ObjectAccessor.getFromObject(this.questInfo,["name"]) || CN.QUEST_NOT_DISCOVER_QUEST_NAME;
      }
      
      private function getArea() : Object
      {
         questType = ObjectAccessor.getFromObject(this.questInfo,["type"]);
         return this.getAreaNameById(questType);
      }
      
      public function getItemCount(param1:int) : int
      {
         return API.dataCenter.isBagExistItem(param1);
      }
      
      public function update() : void
      {
         this.setItemRequire();
      }
      
      public function getItemRequireTotal(param1:int) : int
      {
         if(items[param1])
         {
            return items["count"];
         }
         return -1;
      }
      
      public function onQuestProgessUpdate(param1:int, param2:String, param3:Object) : void
      {
         if(!isLoaded)
         {
            this._callFunctions["progress"] = [param1,param2,param3];
            return;
         }
         switch(param2)
         {
            case "mob":
               this.updateConditionData(param3,mobs);
               break;
            case "item":
               this.updateConditionData(param3,items);
               break;
            case "npc":
               this.updateConditionData(param3,npcs);
               break;
            case "pet":
               this.updateConditionData(param3,pets);
               break;
            case "equip":
               this.updateConditionData(param3,equips);
               break;
            case "kill":
               this.updateConditionData(param3,kills);
               break;
            case "useitem":
               this.updateConditionData(param3,useItems);
               break;
            case "lvmin":
               finishedLevels = param3[0];
               break;
            case "charge":
               charge = param3[0];
               break;
            case "strength":
               this.updateConditionData(param3,strengths);
               break;
            case "merge":
               this.updateConditionData(param3,merges);
               break;
            case "inlay":
               this.updateConditionData(param3,inlays);
         }
         this.setItemRequire();
      }
      
      public function isLoopQuest() : Boolean
      {
         switch(questType)
         {
            case DAILY_QUEST:
               return true;
            case WEEKLY_QUEST:
               return true;
            case BANGHUI_QUEST:
               return true;
            default:
               return false;
         }
      }
      
      public function getEncourage() : String
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc7_:String = null;
         var _loc8_:Object = null;
         var _loc1_:String = "";
         var _loc2_:String = "";
         _loc3_ = ObjectAccessor.getFromObject(this.act,["1","exp"]);
         if(_loc3_)
         {
            _loc1_ = _loc1_.concat("\n",CN.CHARACTOR_EXP,"：",_loc3_);
            _loc2_ = _loc2_.concat("，",CN.CHARACTOR_EXP," ",_loc3_);
         }
         _loc4_ = ObjectAccessor.getFromObject(this.act,["1","money"]);
         if(_loc4_)
         {
            _loc1_ = _loc1_.concat("\n",CN.CHARACTOR_GOLD_COIN,"：",_loc4_);
            _loc2_ = _loc2_.concat("，",CN.CHARACTOR_GOLD_COIN," ",_loc4_);
         }
         _loc5_ = ObjectAccessor.getFromObject(this.act,["1","zq"]);
         if(_loc5_)
         {
            _loc1_ = _loc1_.concat("\n" + LangUtil.get("CHARACTOR_BREATH"),"：",_loc5_);
            _loc2_ = _loc2_.concat("，" + LangUtil.get("CHARACTOR_BREATH"),_loc5_);
         }
         if(this.isFamillyQuest())
         {
            _loc7_ = ObjectAccessor.getFromObject(this.act,["1","bang_money"]);
            _loc1_ = _loc1_.concat("\n" + LangUtil.get("FAMILLY_QUEST_ENCOURGE"),"：",_loc7_);
            _loc2_ = _loc2_.concat("，" + LangUtil.get("FAMILLY_QUEST_ENCOURGE"),"：",_loc7_);
         }
         _loc1_ = _loc1_.substring(1,_loc1_.length);
         _loc2_ = _loc2_.substring(1,_loc2_.length);
         encourageItems = new Array();
         var _loc6_:Object = ObjectAccessor.getFromObject(this.act,["1","item"]);
         if(_loc6_)
         {
            for each(_loc8_ in _loc6_)
            {
               if(!_loc8_.hasOwnProperty("job") || _loc8_.job == API.dataCenter.stats.job)
               {
                  encourageItems.push(_loc8_);
               }
            }
         }
         _loc6_ = ObjectAccessor.getFromObject(this.act,["1","equip"]);
         if(_loc6_)
         {
            for each(_loc8_ in _loc6_)
            {
               if(!_loc8_.hasOwnProperty("job") || _loc8_.job == API.dataCenter.stats.job)
               {
                  encourageItems.push(_loc8_);
               }
            }
         }
         this.simpleEncourge = _loc2_;
         return _loc1_;
      }
      
      public function gotoQuestPoint() : void
      {
         var _loc1_:Array = getQuestPoint();
         if(_loc1_ != null)
         {
            API.ui.qusetClickText(_loc1_[0],_loc1_[1],_loc1_[2]);
         }
      }
      
      private function getAcceptedQuestDescription() : String
      {
         return ObjectAccessor.getFromObject(this.questInfo,["desc",1]);
      }
      
      private function initData() : void
      {
         items = this.getConditionData("item");
         pets = this.getConditionData("pet");
         mobs = this.getConditionData("mob");
         npcs = this.getConditionData("npc");
         equips = this.getConditionData("equip");
         useItems = this.getConditionData("useitem");
         kills = this.getConditionData("kill");
         strengths = this.getConditionData("strength");
         merges = this.getConditionData("merge");
         inlays = this.getConditionData("inlay");
         this.encourage = this.getEncourage();
      }
      
      public function getMobKillTotal(param1:int) : int
      {
         if(mobs[param1])
         {
            return mobs["count"];
         }
         return -1;
      }
      
      private function setItemRequire() : String
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc11_:Object = null;
         var _loc12_:Object = null;
         var _loc14_:String = null;
         var _loc15_:int = 0;
         var _loc16_:int = 0;
         var _loc17_:String = null;
         var _loc18_:int = 0;
         var _loc19_:String = null;
         var _loc1_:String = "";
         var _loc2_:Boolean = true;
         for each(_loc3_ in items)
         {
            _loc14_ = getItemName(_loc3_.id);
            _loc15_ = int(_loc3_.count);
            _loc16_ = int(_loc3_.finishedNum);
            _loc17_ = COLOR_COUNT;
            if(_loc16_ >= _loc15_)
            {
               _loc16_ = _loc15_;
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            if(_loc3_["npc"])
            {
               _loc1_ = _loc1_.concat(LangUtil.get("QUEST_SHOWJI"),"<font color=\'#00ff00\'>#tc",_loc3_.id,"-",_loc3_["npc"],"#</font>",_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            }
            else if(Boolean(_loc3_["mob"]) && Boolean(_loc3_["map"]))
            {
               _loc1_ = _loc1_.concat(LangUtil.get("QUEST_SHOWJI"),"<font color=\'#00ff00\'>","#tc",_loc3_.id,"-",_loc3_.mob,"-",_loc3_.map,"#</font>",_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            }
            else if(_loc3_["cash"])
            {
               _loc14_ = "<a href=\'event:sch" + _loc3_.id + "\'>" + _loc14_ + "</a>";
               _loc1_ += LangUtil.get("QUEST_SHOWJI") + "<font color=\'#00ff00\'>" + _loc14_ + "</font> " + _loc17_ + "(" + _loc16_ + "/" + _loc15_ + ")#k\n";
            }
            else
            {
               _loc1_ += LangUtil.get("QUEST_SHOWJI") + "<font color=\'#00ff00\'>" + _loc14_ + "</font> " + _loc17_ + "(" + _loc16_ + "/" + _loc15_ + ")#k\n";
            }
            if(_loc3_.hasOwnProperty("desc"))
            {
               _loc1_ += _loc3_.desc + "\n";
            }
            else if(Boolean(_loc3_["mob"]) && Boolean(_loc3_["map"]))
            {
               _loc1_ = _loc1_.concat(LangUtil.get("QUEST_JISHA").substr(0,2),"<font color=\'#00ff00\'>","#o",_loc3_["mob"],"-",_loc3_["map"],"#</font>",LangUtil.get("QUEST_KEHUODE"),QuestInfoData.getItemName(_loc3_.id) + "\n");
            }
            else if(_loc3_["npc"])
            {
               _loc1_ += LangUtil.get("QUEST_BAIFANG") + "<font color=\'#00ff00\'><a href=\'event:npc" + _loc3_["npc"] + "\'>" + StringTool.getNpcString(_loc3_["npc"]) + "</a></font>" + LangUtil.get("QUEST_KEGOUMAIWUPIN") + _loc14_ + "\n";
            }
         }
         for each(_loc4_ in equips)
         {
            _loc14_ = getItemName(_loc4_.id);
            _loc15_ = int(_loc4_.count);
            _loc16_ = int(_loc4_.finishedNum);
            if(_loc16_ >= _loc15_)
            {
               _loc16_ = _loc15_;
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            if(_loc4_["npc"])
            {
               _loc1_ = _loc1_.concat(LangUtil.get("QUEST_SHOWJI"),"<font color=\'#00ff00\'>#tc",_loc4_.id,"-",_loc4_["npc"],"#</font>",_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            }
            else if(Boolean(_loc4_["mob"]) && Boolean(_loc4_["map"]))
            {
               _loc1_ = _loc1_.concat(LangUtil.get("QUEST_SHOWJI"),"<font color=\'#00ff00\'>#o",_loc4_.id,"-",_loc4_["map"],"#</font>",_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            }
            else
            {
               _loc1_ += LangUtil.get("QUEST_SHOWJI") + "<font color=\'#00ff00\'>" + _loc14_ + "</font> " + _loc17_ + "(" + _loc16_ + "/" + _loc15_ + ")#k\n";
            }
            if(_loc4_.hasOwnProperty("desc"))
            {
               _loc1_ += _loc4_.desc + "\n";
            }
            else if(Boolean(_loc4_["mob"]) && Boolean(_loc4_["map"]))
            {
               _loc1_ = _loc1_.concat(LangUtil.get("QUEST_JISHA").substr(0,2),"<font color=\'#00ff00\'>","#o",_loc4_["mob"],"-",_loc4_["map"],"#</font>",LangUtil.get("QUEST_KEHUODE"),QuestInfoData.getItemName(_loc4_.id) + "\n");
            }
            else if(_loc4_["npc"])
            {
               _loc1_ += LangUtil.get("QUEST_BAIFANG") + "<font color=\'#00ff00\'><a href=\'event:npc" + _loc4_["npc"] + "\'>" + StringTool.getNpcString(_loc4_["npc"]) + "</a></font>" + LangUtil.get("QUEST_KEGOUMAIWUPIN") + _loc14_ + "\n";
            }
         }
         for each(_loc5_ in mobs)
         {
            _loc16_ = int(_loc5_.finishedNum);
            _loc15_ = int(_loc5_.count);
            if(_loc16_ >= _loc15_)
            {
               _loc16_ = _loc15_;
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            _loc18_ = int(_loc5_.map);
            _loc1_ = _loc1_.concat(LangUtil.get("QUEST_SHAGUAI"),"<font color=\'#00ff00\'>","#o",_loc5_.id,"-",_loc18_,"#</font>",_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            if(_loc5_.hasOwnProperty("desc"))
            {
               _loc1_ += _loc5_.desc + "\n";
            }
         }
         for each(_loc6_ in npcs)
         {
            _loc14_ = StringTool.getNpcNameWidthMapName(_loc6_.id);
            _loc16_ = int(_loc6_.finishedNum);
            _loc15_ = int(_loc6_.count);
            _loc19_ = "";
            if(_loc16_ >= _loc15_)
            {
               _loc19_ = "00ff00\'>(" + LangUtil.get("QUEST_ZHAODAO") + ")";
            }
            else
            {
               _loc19_ = "ff0000\'>(" + LangUtil.get("QUEST_WEIZHAODAO") + ")";
               _loc2_ = false;
            }
            _loc1_ += LangUtil.get("QUEST_XUNZHAO") + "<font color=\'#00ff00\'><a href=\'event:npc" + _loc6_.id + "\'>" + _loc14_ + "</a></font><font color=\'#" + _loc19_ + "</font>\n";
            if(_loc6_.hasOwnProperty("desc"))
            {
               _loc1_ += _loc6_.desc + "\n";
            }
         }
         for each(_loc7_ in pets)
         {
            _loc14_ = StringTool.getMobString(_loc7_.mob);
            _loc16_ = int(_loc7_.finishedNum);
            _loc15_ = int(_loc7_.count);
            if(_loc16_ >= _loc15_)
            {
               _loc16_ = _loc15_;
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            _loc18_ = int(_loc7_.map);
            _loc1_ = _loc1_.concat(LangUtil.get("QUEST_PUHUO"),"<font color=\'#00ff00\'><a href=\'event:mob" + _loc7_.mob + "-" + _loc18_ + "\'>",_loc14_,"</a></font>",_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            if(_loc7_.hasOwnProperty("desc"))
            {
               _loc1_ += _loc7_.desc + "\n";
            }
         }
         for each(_loc8_ in useItems)
         {
            _loc14_ = StringTool.getItemString(_loc8_.id);
            _loc16_ = int(_loc8_.finishedNum);
            _loc15_ = int(_loc8_.count);
            if(_loc16_ >= _loc15_)
            {
               _loc16_ = _loc15_;
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            if(_loc8_["cash"])
            {
               _loc14_ = "<a href=\'event:sch" + _loc8_.id + "\'>" + _loc14_ + "</a>";
            }
            _loc1_ = _loc1_.concat(LangUtil.get("QUEST_SHIYONG"),"<font color=\'#00ff00\'>",_loc14_,"</font>",_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            if(_loc8_.hasOwnProperty("desc"))
            {
               _loc1_ += _loc8_.desc + "\n";
            }
         }
         for each(_loc9_ in kills)
         {
            _loc16_ = int(_loc9_.finishedNum);
            _loc15_ = int(_loc9_.count);
            if(_loc16_ >= _loc15_)
            {
               _loc16_ = _loc15_;
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            _loc1_ = _loc1_.concat(LangUtil.get("QUEST_JISHA"),"<font color=\'#00ff00\'>",LangUtil.get("QUEST_QITAWANJIA"),"</font>",_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            if(_loc9_.hasOwnProperty("desc"))
            {
               _loc1_ += _loc9_.desc + "\n";
            }
         }
         if(finishedLevels)
         {
            if(finishedLevels.curr >= finishedLevels.count)
            {
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            _loc1_ = _loc1_.concat(LangUtil.get("QUEST_DADAODENGJI"),_loc17_,"(",finishedLevels.curr,"/",finishedLevels.count,")#k\n");
         }
         if(charge)
         {
            if(charge.curr >= charge.count)
            {
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            _loc1_ = _loc1_.concat(LangUtil.get("QUEST_LEIJICHONGZHIYUANBAO"),_loc17_,"(",charge.curr,"/",charge.count,")#k\n");
         }
         for each(_loc10_ in strengths)
         {
            _loc16_ = int(_loc10_.finishedNum);
            _loc15_ = int(_loc10_.count);
            if(_loc16_ >= _loc15_)
            {
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            _loc1_ = _loc1_.concat(LangUtil.get("QUEST_ZHUANGBEIQIANGHUA"),_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            if(_loc10_.hasOwnProperty("desc"))
            {
               _loc1_ += _loc10_.desc + "\n";
            }
         }
         for each(_loc11_ in merges)
         {
            _loc16_ = int(_loc11_.finishedNum);
            _loc15_ = int(_loc11_.count);
            if(_loc16_ >= _loc15_)
            {
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            _loc1_ = _loc1_.concat(LangUtil.get("QUEST_BAOSHIHECHENG"),_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            if(_loc11_.hasOwnProperty("desc"))
            {
               _loc1_ += _loc11_.desc + "\n";
            }
         }
         for each(_loc12_ in inlays)
         {
            _loc16_ = int(_loc12_.finishedNum);
            _loc15_ = int(_loc12_.count);
            if(_loc16_ >= _loc15_)
            {
               _loc17_ = COLOR_NPC;
            }
            else
            {
               _loc17_ = COLOR_COUNT;
               _loc2_ = false;
            }
            _loc1_ = _loc1_.concat(LangUtil.get("QUEST_BAOSHIXIANGQIAN"),_loc17_,"(",_loc16_,"/",_loc15_,")#k\n");
            if(_loc12_.hasOwnProperty("desc"))
            {
               _loc1_ += _loc12_.desc + "\n";
            }
         }
         if(_loc2_ && this.status != STATUS_NOT_ACCEPTED && [6001,6003].indexOf(questId) == -1)
         {
            this.status = STATUS_COMPLETED;
         }
         var _loc13_:QuestDataManager = QuestDataManager.getInstance();
         if(questId == 6001 && _loc13_.getQuestionById(8001,_loc13_.startQuestions) == null && _loc13_.getQuestionById(8001,_loc13_.waitQuestions) == null)
         {
            this.status = STATUS_COMPLETED;
         }
         require = _loc1_;
         return _loc1_;
      }
      
      public function getEqpCount(param1:int) : int
      {
         var _loc4_:IItem = null;
         var _loc2_:ItemList = API.dataCenter.equippedItems;
         var _loc3_:int = 0;
         for each(_loc4_ in _loc2_)
         {
            if(_loc4_.itemId == param1)
            {
               _loc3_ = 1;
               break;
            }
         }
         return _loc3_;
      }
      
      public function isFamillyQuest() : Boolean
      {
         switch(questType)
         {
            case BANGHUI_QUEST:
               return true;
            default:
               return false;
         }
      }
      
      private function updateConditionData(param1:Object, param2:Dictionary) : void
      {
         var _loc3_:String = null;
         if(!param1)
         {
            return;
         }
         for(_loc3_ in param1)
         {
            if(param2[_loc3_])
            {
               param2[_loc3_].finishedNum = param1[_loc3_].curr;
               param2[_loc3_].count = param1[_loc3_].count;
            }
         }
      }
      
      private function getAreaNameById(param1:String) : Object
      {
         switch(param1)
         {
            case QuestInfoData.TRUNK_QUEST:
               return {
                  "name":LangUtil.get("QUEST_ZHUXIANRENWU"),
                  "order":0
               };
            case QuestInfoData.BRANCH_QUEST:
               return {
                  "name":LangUtil.get("QUEST_ZHIXIANRENWU"),
                  "order":8
               };
            case QuestInfoData.DAILY_QUEST:
               return {
                  "name":LangUtil.get("QUSET_RIAHUANRENWU"),
                  "order":1
               };
            case QuestInfoData.WEEKLY_QUEST:
               return {
                  "name":LangUtil.get("QUEST_ZHOUHUANRENWU"),
                  "order":2
               };
            case QuestInfoData.MONTHLY_QUEST:
               return {
                  "name":LangUtil.get("QUEST_YUEHUANRENWU"),
                  "order":7
               };
            case QuestInfoData.LOOP_QUEST:
               return {
                  "name":LangUtil.get("QUEST_GUAJIRENWU"),
                  "order":6
               };
            case QuestInfoData.HUODONG_QUEST:
               return {
                  "name":LangUtil.get("QUEST_HUODONG"),
                  "order":5
               };
            case QuestInfoData.HUSONG_QUEST:
               return {
                  "name":LangUtil.get("QUEST_HUSONG"),
                  "order":3
               };
            case QuestInfoData.BANGHUI_QUEST:
               return {
                  "name":LangUtil.get("QUEST_BANGHUI"),
                  "order":4
               };
            default:
               return {
                  "name":"",
                  "order":-1
               };
         }
      }
      
      public function onQuestProgessUpdateAll(param1:int, param2:Object) : void
      {
         this.status = param1;
         if(!isLoaded)
         {
            this._callFunctions["all"] = [param1,param2];
            return;
         }
         if(param2.hasOwnProperty("mob"))
         {
            this.updateConditionData(param2.mob,mobs);
         }
         if(param2.hasOwnProperty("item"))
         {
            this.updateConditionData(param2.item,items);
         }
         if(param2.hasOwnProperty("npc"))
         {
            this.updateConditionData(param2.npc,npcs);
         }
         if(param2.hasOwnProperty("pet"))
         {
            this.updateConditionData(param2.pet,pets);
         }
         if(param2.hasOwnProperty("equip"))
         {
            this.updateConditionData(param2.equip,equips);
         }
         if(param2.hasOwnProperty("kill"))
         {
            this.updateConditionData(param2.kill,kills);
         }
         if(param2.hasOwnProperty("useitem"))
         {
            this.updateConditionData(param2.useitem,useItems);
         }
         if(param2.hasOwnProperty("lvmin"))
         {
            finishedLevels = param2.lvmin[0];
         }
         if(param2.hasOwnProperty("charge"))
         {
            charge = param2.charge[0];
         }
         if(param2.hasOwnProperty("strength"))
         {
            this.updateConditionData(param2.strength,strengths);
         }
         if(param2.hasOwnProperty("merge"))
         {
            this.updateConditionData(param2.merge,merges);
         }
         if(param2.hasOwnProperty("inlay"))
         {
            this.updateConditionData(param2.inlay,inlays);
         }
         this.setItemRequire();
      }
      
      private function getMinLevel() : int
      {
         return parseInt(ObjectAccessor.getFromObject(this.check,["0","lvmin"]));
      }
      
      private function initObjects() : void
      {
         this.configure = PicTool.getQuestObject(questId);
         if(this.configure)
         {
            this.onDataCompelete(null);
         }
         else
         {
            isLoaded = false;
            this._callFunctions = new Dictionary(true);
            if(QuestDataManager.getInstance().loadQuests.indexOf(questId) == -1)
            {
               QuestDataManager.getInstance().loadQuests.push(questId);
            }
            DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.onDataCompelete);
         }
      }
      
      private function getConditionData(param1:String) : Dictionary
      {
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc2_:Object = ObjectAccessor.getFromObject(this.check,["1",param1]);
         var _loc3_:Dictionary = new Dictionary(true);
         if(_loc2_)
         {
            _loc4_ = 0;
            for each(_loc5_ in _loc2_)
            {
               switch(param1)
               {
                  case "item":
                     _loc5_.finishedNum = this.getItemCount(_loc5_.id);
                     break;
                  case "pet":
                     _loc5_.finishedNum = 0;
                     break;
                  case "mob":
                     _loc5_.finishedNum = 0;
                     break;
                  case "npc":
                     _loc5_.finishedNum = 0;
                     break;
                  case "equip":
                     _loc5_.finishedNum = this.getItemCount(_loc5_.id);
                     break;
                  case "useitem":
                     _loc5_.finishedNum = 0;
                     break;
                  case "kill":
                     _loc5_.finishedNum = 0;
                     _loc5_.id = _loc4_;
               }
               _loc3_[_loc5_.id] = _loc5_;
               _loc4_++;
            }
         }
         return _loc3_;
      }
      
      public function updateQuest(param1:QuestStatusInfo) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         if(!isLoaded)
         {
            this._callFunctions["update"] = [param1];
            return;
         }
         order = param1.loopId;
         finishCount = param1.finishCount;
         if(param1.dynamicData)
         {
            if(questType == QuestInfoData.HUODONG_QUEST)
            {
               _loc3_ = param1.dynamicData.act;
               for(_loc4_ in _loc3_)
               {
                  this.act[1][_loc4_] = _loc3_[_loc4_];
               }
               _loc2_ = param1.dynamicData.check;
               for(_loc4_ in _loc2_)
               {
                  this.check[1][_loc4_] = _loc2_[_loc4_];
               }
            }
            else if(this.isLoopQuest())
            {
               _loc2_ = param1.dynamicData.check;
               difiiculty = _loc2_.info.level;
               this.check[1] = _loc2_;
               _loc3_ = param1.dynamicData.act;
               this.act[1] = _loc3_;
               richDegree = _loc3_.info.level;
               this.actEx = param1.dynamicData.actEx;
               if(endNpcId <= 0)
               {
                  endNpcId = param1.dynamicData.npc;
               }
               if(param1.dynamicData.daily_cooldown)
               {
                  this.remainSeconds = param1.dynamicData.daily_cooldown.remain_seconds;
               }
            }
            else if(this.isHuSongQuest())
            {
               _loc2_ = param1.dynamicData.check;
               difiiculty = _loc2_.info.level;
               this.check[1] = _loc2_;
               _loc3_ = param1.dynamicData.act;
               this.act[1] = _loc3_;
               richDegree = _loc3_.info.level;
               this.actEx = param1.dynamicData.actEx;
               if(endNpcId <= 0)
               {
                  endNpcId = param1.dynamicData.npc;
               }
            }
            this.initData();
            this.setEncourageEx();
         }
         this.onQuestProgessUpdateAll(param1.status,param1.data);
      }
      
      public function isQuitable() : Boolean
      {
         return true;
      }
      
      private function getNpcId() : int
      {
         return ObjectAccessor.getFromObject(this.configure,["npc",0]) as int;
      }
      
      private function getCompletedQuestDescription() : String
      {
         return ObjectAccessor.getFromObject(this.questInfo,["desc",2]);
      }
      
      private function onDataCompelete(param1:DatManagerEvent) : void
      {
         if(param1)
         {
            if(!(param1.datType == ImgType.Quest && questId + "" == param1.id))
            {
               return;
            }
            DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.onDataCompelete);
            this.configure = PicTool.getQuestObject(questId);
            QuestDataManager.getInstance().loadOneQuestCompelete(questId);
         }
         this.questInfo = ObjectAccessor.getFromObject(this.configure,"info");
         this.act = ObjectAccessor.getFromObject(this.configure,"act");
         this.check = ObjectAccessor.getFromObject(this.configure,"check");
         this.npcId = this.getNpcId();
         this.endNpcId = ObjectAccessor.getFromObject(this.configure,["npc",1]) as int;
         this.category = this.getArea();
         this.name = this.getName();
         this.requestLevel = this.getMinLevel();
         this.descNotAccepted = this.getNotAcceptedQuestDescription();
         this.descAccepted = this.getAcceptedQuestDescription();
         this.descCompleted = this.getCompletedQuestDescription();
         this.initData();
         if(this.questInfo.hasOwnProperty("loopCount"))
         {
            this.totalOrder = this.questInfo.loopCount;
         }
         isLoaded = true;
         if(param1)
         {
            dispatchEvent(new Event(DATA_COMPELETE));
            if(this._callFunctions["progress"])
            {
               this.onQuestProgessUpdate(this._callFunctions["progress"][0],this._callFunctions["progress"][1],this._callFunctions["progress"][2]);
               this._callFunctions["progress"] = null;
            }
            if(this._callFunctions["all"])
            {
               this.onQuestProgessUpdateAll(this._callFunctions["all"][0],this._callFunctions["all"][1]);
               this._callFunctions["all"] = null;
            }
            if(this._callFunctions["update"])
            {
               this.updateQuest(this._callFunctions["update"][0]);
               this._callFunctions["update"] = null;
            }
         }
      }
      
      private function getMinLevelString() : String
      {
         if(this.getMinLevel() > 0)
         {
            return CN.replaceString(CN.CHARACTOR_HEREINBEFORE_LEVEL,this.getMinLevel());
         }
         return "";
      }
      
      public function gotoMonsterPoint(param1:int, param2:int, param3:int) : void
      {
         API.ui.qusetClickText(param1,param2,param3);
      }
      
      public function isHuSongQuest() : Boolean
      {
         switch(questType)
         {
            case HUSONG_QUEST:
               return true;
            default:
               return false;
         }
      }
      
      private function getNotAcceptedQuestDescription() : String
      {
         return ObjectAccessor.getFromObject(this.questInfo,["desc",0]);
      }
   }
}

