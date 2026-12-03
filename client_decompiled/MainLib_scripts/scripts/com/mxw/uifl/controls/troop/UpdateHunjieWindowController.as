package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   
   public class UpdateHunjieWindowController
   {
      
      private static var updateHunjie:UpdateHunjieWindowController;
      
      public var isInputHunjie:Boolean;
      
      public function UpdateHunjieWindowController()
      {
         super();
      }
      
      public static function getInstance() : UpdateHunjieWindowController
      {
         if(updateHunjie == null)
         {
            updateHunjie = new UpdateHunjieWindowController();
         }
         return updateHunjie;
      }
      
      public function getHunjieEffect(param1:Object = null) : Array
      {
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:Array = [];
         var _loc3_:Object = param1 == null ? ItemFactory.createSingleItem(WeddingWindowController.getInstance().Data.hunjieId) : param1;
         if(_loc3_.ringPairList)
         {
            _loc4_ = _loc3_.ringPairList;
            _loc5_ = int(_loc4_.length);
            _loc6_ = 0;
            while(_loc6_ < _loc5_)
            {
               _loc2_.push(ItemFactory.createSingleItem(_loc4_[_loc6_].itemId));
               _loc6_++;
            }
         }
         return _loc2_;
      }
      
      public function setNextHunjieData(param1:Object) : void
      {
         if(API.ui.content.updateHunjieWindow)
         {
            if(param1.stage > this.getHunjieItem().stage)
            {
               API.ui.content.updateHunjieWindow.setNextHunjieItemData(param1);
               API.ui.content.updateHunjieWindow.setNextHunjieAbility(this.getHunjieAbility(param1));
               API.ui.content.updateHunjieWindow.setNextEffect(this.getHunjieEffect(param1));
            }
            else
            {
               API.ui.addNotice(LangUtil.get("UPDATE_HUNJIE_WINDOW_XIAYIJIE_DAYUDANGQIANDE"));
            }
         }
      }
      
      public function requestTaInf() : void
      {
         if(Boolean(API.ui.content.troopWindow) && Boolean(API.ui.content.troopWindow.consortPane))
         {
            API.client.Friend_requestTaInfo();
         }
      }
      
      public function hideInputCursor() : void
      {
         if(API.ui.content.updateHunjieWindow)
         {
            API.ui.content.updateHunjieWindow.hideInputCursor();
         }
      }
      
      public function removeDateNext() : void
      {
         API.ui.content.updateHunjieWindow.removeDateNext();
      }
      
      public function setCurHunjieData() : void
      {
         if(API.ui.content.updateHunjieWindow)
         {
            API.ui.content.updateHunjieWindow.removeDateCur();
            API.ui.content.updateHunjieWindow.removeDateNext();
            API.ui.content.updateHunjieWindow.setCurHunjieItemData(this.getHunjieItem());
            API.ui.content.updateHunjieWindow.setCurHunjieAbility(this.getHunjieAbility());
            API.ui.content.updateHunjieWindow.setHunjieEffect(this.getHunjieEffect());
         }
      }
      
      public function getHunjieItem() : Object
      {
         return ItemFactory.createSingleItem(WeddingWindowController.getInstance().Data.hunjieId);
      }
      
      public function getHunjieAbility(param1:Object = null) : Array
      {
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:SkillInfo = null;
         var _loc8_:Object = null;
         var _loc2_:Array = [];
         var _loc3_:Object = param1 == null ? ItemFactory.createSingleItem(WeddingWindowController.getInstance().Data.hunjieId) : param1;
         if(_loc3_.exceptionList)
         {
            _loc4_ = _loc3_.exceptionList;
            _loc5_ = int(_loc4_.length);
            _loc6_ = 0;
            while(_loc6_ < _loc5_)
            {
               _loc7_ = new SkillInfo();
               _loc7_.id = _loc4_[_loc6_].skillId;
               _loc7_.skillLevel = _loc4_[_loc6_].skillLevel;
               _loc8_ = API.dataCenter.createSkillObject(_loc7_);
               _loc2_.push(_loc8_);
               _loc6_++;
            }
         }
         return _loc2_;
      }
   }
}

