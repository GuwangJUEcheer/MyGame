package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.data.CharApInfo;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   import com.mxw.uifl.utils.ChatUtil;
   
   public class ConsorPaneController
   {
      
      private static var consorController:ConsorPaneController;
      
      public static const DEFAULT_SHOW_CHAT_COUNT:int = 30;
      
      public static const INPUT_MAX_CHARS:int = 40;
      
      public static const DONG_TA_TIME:int = 3;
      
      private var _hunjieItemData:Object;
      
      public var _charData:Object;
      
      public var _shenqiItems:Array;
      
      public var chatMsgListData:Array = [];
      
      public var _lingQiitems:Array;
      
      private var hunjieSkillArr:Array;
      
      public var _hunjieItems:Array;
      
      public var _equippedItems:Array;
      
      public var _apInfoData:Object;
      
      public var _isOnline:Boolean;
      
      public function ConsorPaneController()
      {
         super();
      }
      
      public static function getInstance() : ConsorPaneController
      {
         if(consorController == null)
         {
            consorController = new ConsorPaneController();
         }
         return consorController;
      }
      
      private function putMsgIntoTroop(param1:Object) : void
      {
         this.chatMsgListData.push(param1);
         if(Boolean(API.ui.content.troopWindow) && Boolean(API.ui.content.troopWindow.consortPane))
         {
            API.ui.content.troopWindow.consortPane.addMsgToContentPane(param1);
         }
      }
      
      private function getFuqiSkillData() : Array
      {
         return [API.dataCenter.getSkillObject(Job0.couple3),API.dataCenter.getSkillObject(Job0.couple4),API.dataCenter.getSkillObject(Job0.couple5),API.dataCenter.getSkillObject(Job0.couple6)];
      }
      
      private function getHenjieItemData() : Object
      {
         this._hunjieItemData = ItemFactory.createSingleItem(WeddingWindowController.getInstance().Data.hunjieId);
         return this._hunjieItemData;
      }
      
      private function getHunjieAbility() : Array
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         this.hunjieSkillArr = [];
         if(this._hunjieItemData.exceptionList)
         {
            _loc1_ = this._hunjieItemData.exceptionList;
            _loc2_ = int(_loc1_.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = API.dataCenter.getSkillObject(_loc1_[_loc3_].skillId);
               _loc4_.floor = _loc1_[_loc3_].skillLevel;
               this.hunjieSkillArr.push(_loc4_);
               _loc3_++;
            }
         }
         return this.hunjieSkillArr;
      }
      
      public function setChatList(param1:Object) : void
      {
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc2_:int = 0;
         while(_loc2_ < param1.wordslist.length)
         {
            _loc3_ = param1.wordslist[_loc2_];
            _loc4_ = ChatUtil.formatMessagePeiou(_loc3_.msg,_loc3_.time,_loc3_.from);
            this.chatMsgListData.push({
               "id":_loc2_,
               "message":_loc4_
            });
            _loc2_++;
         }
      }
      
      public function setTip(param1:Object) : void
      {
         var _loc2_:String = ChatUtil.formatMessagePeiou(param1.msg,param1.time,param1.from);
         var _loc3_:Object = {
            "id":this.chatMsgListData.length,
            "message":_loc2_
         };
         this.putMsgIntoTroop(_loc3_);
      }
      
      public function deleteMsg(param1:int) : void
      {
         if(param1 >= this.chatMsgListData.length)
         {
            return;
         }
         var _loc2_:int = int(this.chatMsgListData.length);
         var _loc3_:int = 0;
         while(_loc3_ < this.chatMsgListData.length)
         {
            if(this.chatMsgListData[_loc3_].id == param1)
            {
               this.chatMsgListData.splice(_loc3_,1);
            }
            _loc3_++;
         }
         var _loc4_:int = int(this.chatMsgListData.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            if(this.chatMsgListData[_loc5_].id > param1)
            {
               --this.chatMsgListData[_loc5_].id;
            }
            _loc5_++;
         }
         if(Boolean(API.ui.content.troopWindow) && Boolean(API.ui.content.troopWindow.consortPane))
         {
            API.ui.content.troopWindow.consortPane.setMsgData(this.chatMsgListData);
         }
      }
      
      public function updateConsortPane() : void
      {
         if(Boolean(API.ui.content.troopWindow) && Boolean(API.ui.content.troopWindow.consortPane))
         {
            API.ui.content.troopWindow.showConsortPane();
            API.ui.content.troopWindow.consortPane.setFuqiSkill(this.getFuqiSkillData());
            API.ui.content.troopWindow.consortPane.removehunjieItemData();
            if(WeddingWindowController.getInstance().isWedding)
            {
               this.setYupeiItemData();
            }
            else
            {
               this.removeMsgDataAll();
            }
         }
      }
      
      public function setData(param1:CharacterFullInfo, param2:CharApInfo) : void
      {
         if(param1.cid == -1)
         {
            this._isOnline = false;
         }
         else
         {
            this._isOnline = true;
         }
         this._apInfoData = param2;
         this._equippedItems = ItemFactory.createInitEqpedItems(param1.equippedItems);
         this._shenqiItems = ItemFactory.createInitShenQitems(param1.shenqiItems);
         this._hunjieItems = ItemFactory.createInitHunjietems(param1.ringItems);
         this._lingQiitems = ItemFactory.createInitLingQiItems(param1.lingQiItems);
         this._charData = API.dataCenter.getCharacterInfo(param1);
         if(Boolean(API.ui.content.troopWindow) && Boolean(API.ui.content.troopWindow.isSelectTab3))
         {
            API.ui.content.troopWindow.showConsortPane();
            API.ui.content.troopWindow.consortPane.setFuqiSkill(this.getFuqiSkillData());
            API.ui.content.troopWindow.consortPane.setMsgData(this.chatMsgListData);
            API.ui.content.troopWindow.consortPane.removehunjieItemData();
            if(WeddingWindowController.getInstance().isWedding)
            {
               this.setYupeiItemData();
            }
         }
      }
      
      private function setYupeiItemData() : void
      {
         API.ui.content.troopWindow.consortPane.setHunjieItemData(this.getHenjieItemData());
         API.ui.content.troopWindow.consortPane.setHunjieAbility(this.getHunjieAbility());
      }
      
      public function removeMsgDataAll() : void
      {
         this.chatMsgListData = [];
         if(Boolean(API.ui.content.troopWindow) && Boolean(API.ui.content.troopWindow.consortPane))
         {
            API.ui.content.troopWindow.consortPane.removeMsgDataAll();
         }
      }
      
      public function updateSingleData(param1:Object) : void
      {
         if(API.ui.content.troopWindow.consortPane)
         {
            API.ui.content.troopWindow.consortPane.updateSingleData(param1);
         }
      }
   }
}

