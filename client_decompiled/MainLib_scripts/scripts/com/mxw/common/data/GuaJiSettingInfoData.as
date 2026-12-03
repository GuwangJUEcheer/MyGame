package com.mxw.common.data
{
   public dynamic class GuaJiSettingInfoData
   {
      
      public var isCollectMoney:Boolean = true;
      
      public var autoSellPickedEquip:Boolean = false;
      
      public var collectLevel:int = -1;
      
      public var autoReply:Boolean = false;
      
      public var autoUpgradeSkill:Boolean = false;
      
      public var autoChongWuEat:Boolean = true;
      
      public var autoUseZhenQiDrug:Boolean = false;
      
      public var autoZhangXian:Boolean = true;
      
      public var autoZhanYiEffect:Boolean = true;
      
      public var auotReplyHpType:int = 0;
      
      public var isCollectCaiLiao:Boolean = true;
      
      public var autoAvoidBoss:Boolean = false;
      
      public var autoChongwuSkillId:int = 101;
      
      public var isCollectOthers:Boolean = true;
      
      public var autoSkillId:int;
      
      public var isCollectQuestion:Boolean = true;
      
      public var autoBattleTime:Number = 240;
      
      public var unlimitedAutoBattleTime:Boolean = false;
      
      public var autoWulinEffect:Boolean = true;
      
      public var autoBattleRange:Number = 20;
      
      public var auotReplyHpValue:Number = 70;
      
      public var autoSkillType:int = 0;
      
      public var auotReplyMpType:int = 0;
      
      public var autoZaiSheng:Boolean = true;
      
      public var collectLevelType:int = 0;
      
      public var collectProfession:int = 0;
      
      public var autoShouhu:Boolean = true;
      
      public var autoChongWuSkillType:int = 0;
      
      public var isCollectDrug:Boolean = true;
      
      public var autoReplyHp:Boolean = true;
      
      public var autoDaZuo:Boolean = true;
      
      public var autoUseEpDrug:Boolean = false;
      
      public var autoUseChongWuEpDrug:Boolean = false;
      
      public var collectQuality:int = 0;
      
      public var autoCollect:Boolean = true;
      
      public var auotReplyMpValue:Number = 50;
      
      public var autoReplyMp:Boolean = true;
      
      public var autoSellEnabled:Boolean = false;
      
      public var autoSellIngredients:Boolean = false;
      
      public var autoSellFragments:Boolean = false;
      
      public var autoSellBooks:Boolean = false;
      
      public var autoSellMaxLevel:int = 0;
      
      public var autoSellJobIndex:int = 0;
      
      public var autoSellMaxQuality:int = 0;
      
      public function GuaJiSettingInfoData()
      {
         super();
      }
      
      public static function fromObject(param1:Object) : GuaJiSettingInfoData
      {
         var _loc3_:String = null;
         var _loc2_:GuaJiSettingInfoData = new GuaJiSettingInfoData();
         for(_loc3_ in param1)
         {
            if(_loc2_.hasOwnProperty(_loc3_))
            {
               _loc2_[_loc3_] = param1[_loc3_];
            }
         }
         return _loc2_;
      }
   }
}

