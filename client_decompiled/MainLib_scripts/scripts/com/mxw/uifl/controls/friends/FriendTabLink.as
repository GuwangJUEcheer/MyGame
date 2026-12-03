package com.mxw.uifl.controls.friends
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.marry.MyFlowerWindow;
   import com.mxw.uifl.events.FriendPaneEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class FriendTabLink extends Sprite
   {
      
      private var _listGird:FriendGird;
      
      private var _flowerBtn:MButton3;
      
      private var _btnAdd:MButton3;
      
      public function FriendTabLink()
      {
         super();
         this.init();
      }
      
      public function update() : void
      {
         this._listGird.setData(API.dataCenter.friendListData.linkArr);
      }
      
      private function showXianHuaWindow(param1:MouseEvent) : void
      {
         var _loc2_:MyFlowerWindow = API.ui.content.windowMap[UIConfig.MY_FLOWER_WINDOW];
         if(_loc2_)
         {
            API.ui.content.setDOShow(UIConfig.MY_FLOWER_WINDOW,false);
         }
         else
         {
            API.client.requestFlowerInfo(API.dataCenter.stats.id);
         }
      }
      
      private function init() : void
      {
         this._listGird = new FriendGird(FriendWindow2.TYPE_LIKEMAN);
         this.addChild(this._listGird);
         this._btnAdd = new MButtonF();
         this._btnAdd.isScale9Grid = true;
         this._btnAdd.text = CN.FRIEND_ADD;
         this._flowerBtn = new MButtonF();
         this._btnAdd.isScale9Grid = true;
         this._flowerBtn.text = LangUtil.get("ZENGHUA_XIANHUA");
         this._btnAdd.x = this.width - this._btnAdd.width - 30;
         this._flowerBtn.x = 30;
         this._btnAdd.y = this._flowerBtn.y = 276;
         this.addChild(this._btnAdd);
         this.addChild(this._flowerBtn);
         this.addChild(this._listGird);
         this._btnAdd.addEventListener(MouseEvent.CLICK,this.onAddHand);
         this._flowerBtn.addEventListener(MouseEvent.CLICK,this.showXianHuaWindow);
      }
      
      private function onAddHand(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.SELECT_PLAYER_WINDOW_F);
         if(API.ui.content.selectPlayerWindow)
         {
            API.ui.content.selectPlayerWindow.setMultifunctionalBtnText(CN.FRIEND_ADD);
            API.ui.content.selectPlayerWindow.searchType = 1;
            API.ui.content.selectPlayerWindow.bactHandler(this.__confirmAddFriend);
         }
         if(Boolean(API.ui.content.friendWindow) && Boolean(API.ui.content.selectPlayerWindow))
         {
            API.ui.content.selectPlayerWindow.x = API.ui.content.friendWindow.x - API.ui.content.selectPlayerWindow.width;
            API.ui.content.selectPlayerWindow.y = API.ui.content.friendWindow.y;
         }
      }
      
      private function __confirmAddFriend(param1:Object) : void
      {
         var _loc2_:FriendPaneEvent = null;
         if(param1.charName == "")
         {
            MDialog.showMessageDialog(CN.FRIEND_TIP_INPUT_CHAR_NAME,PopUpMananger.stage);
         }
         else
         {
            _loc2_ = new FriendPaneEvent(FriendPaneEvent.ADD_FRIEND,true);
            _loc2_.groupName = "";
            _loc2_.friendName = param1.charName;
            _loc2_.friendId = param1.charId;
            EventManager.dispatchEvent(_loc2_);
         }
      }
   }
}

