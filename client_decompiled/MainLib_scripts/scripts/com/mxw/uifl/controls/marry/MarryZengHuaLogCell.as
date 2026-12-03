package com.mxw.uifl.controls.marry
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.flower.FlowerSenderInfo;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.FriendPaneEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class MarryZengHuaLogCell extends Sprite
   {
      
      private var _bg:DisplayObject;
      
      private var _flowerInfo:FlowerSenderInfo;
      
      private var _time:MGlowLabel;
      
      private var _sendLabel:MLabel;
      
      private var _info:MGlowLabel;
      
      private var _friendLabel:MLabel;
      
      public function MarryZengHuaLogCell()
      {
         super();
         this._bg = new MPane_background();
         addChild(this._bg);
         this._bg.width = 300;
         this._bg.height = 30;
         this._info = new MGlowLabel();
         addChild(this._info);
         this._info.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._info.adjustContent = true;
         this._info.color = UIConfig.UI_WHITE;
         this._info = new MGlowLabel();
         addChild(this._info);
         this._info.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._info.adjustContent = true;
         this._info.color = UIConfig.UI_WHITE;
         this._friendLabel = new MGlowLabel();
         addChild(this._friendLabel);
         this._friendLabel.setPosition(202,this._info.y);
         this._friendLabel.adjustContent = true;
         this._friendLabel.text = LangUtil.get("POPUP_FRIEND");
         this._friendLabel.color = UIConfig.UI_GREEN;
         this._friendLabel.underline = true;
         this._friendLabel.addEventListener(MouseEvent.CLICK,this.clickFriendLabelHandler);
         this._sendLabel = new MGlowLabel();
         addChild(this._sendLabel);
         this._sendLabel.setPosition(262,this._info.y);
         this._sendLabel.adjustContent = true;
         this._sendLabel.color = UIConfig.UI_GREEN;
         this._sendLabel.text = LangUtil.get("XIANHUA_HUI_ZENG");
         this._sendLabel.underline = true;
         this._sendLabel.addEventListener(MouseEvent.CLICK,this.clickSendLabelHandler);
         this._friendLabel.buttonMode = this._friendLabel.useHandCursor = true;
         this._sendLabel.buttonMode = this._sendLabel.useHandCursor = true;
         this._friendLabel.visible = this._sendLabel.visible = false;
         this._time = new MGlowLabel();
         addChild(this._time);
         this._time.setSize(UIConfig.btn_width_four,20);
         this._time.color = UIConfig.UI_YELLOW;
         this._time.setPosition(this._bg.width + UIConfig.BORDER_GAP - 2,this._bg.y + UIConfig.BORDER_GAP);
      }
      
      private function clickSendLabelHandler(param1:MouseEvent) : void
      {
         if(this._flowerInfo)
         {
            MarryTableManager.getInstance().openMarryZengHuaWindow(this._flowerInfo.senderId,this._flowerInfo.senderName,this._flowerInfo.face,this._flowerInfo.level);
         }
      }
      
      public function destroy() : void
      {
         this._friendLabel.removeEventListener(MouseEvent.CLICK,this.clickFriendLabelHandler);
         this._sendLabel.removeEventListener(MouseEvent.CLICK,this.clickSendLabelHandler);
         while(this.numChildren > 0)
         {
            this.removeChildAt(0);
         }
      }
      
      public function setPosition(param1:Number, param2:Number) : void
      {
         this.x = param1;
         this.y = param2;
      }
      
      public function updateView(param1:FlowerSenderInfo, param2:Boolean = false) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(!param1)
         {
            return;
         }
         this._flowerInfo = param1;
         this._friendLabel.visible = this._sendLabel.visible = param2;
         if(param1.flowerid == MarryTableManager.getInstance().rosebuleid)
         {
            this._info.htmlText = CN.replaceString(LangUtil.get("ZENGHUA_INFO_YAOJI_LOG"),param1.senderName + " ",param1.count);
         }
         else
         {
            this._info.htmlText = CN.replaceString(LangUtil.get("ZENGHUA_INFO_LOG"),param1.senderName + " ",param1.count);
         }
         var _loc3_:int = param1.sendTime;
         if(_loc3_ < 60)
         {
            this._time.htmlText = CN.replaceString(LangUtil.get("ZENGHUA_INFO_TIME_1"));
         }
         else
         {
            _loc4_ = _loc3_ / 60;
            if(_loc4_ < 60)
            {
               this._time.htmlText = CN.replaceString(LangUtil.get("ZENGHUA_INFO_TIME"),_loc4_);
            }
            else
            {
               _loc5_ = _loc4_ / 60;
               if(_loc5_ < 24)
               {
                  this._time.htmlText = CN.replaceString(LangUtil.get("ZENGHUA_INFO_XIAOSHI_TIME"),_loc5_);
               }
               else
               {
                  this._time.htmlText = CN.replaceString(LangUtil.get("ZENGHUA_INFO_TIAN_TIME"),_loc5_ / 24);
               }
            }
         }
      }
      
      private function clickFriendLabelHandler(param1:MouseEvent) : void
      {
         var _loc2_:FriendPaneEvent = null;
         if(this._flowerInfo)
         {
            _loc2_ = new FriendPaneEvent(FriendPaneEvent.ADD_FRIEND);
            _loc2_.friendName = this._flowerInfo.senderName;
            _loc2_.friendId = this._flowerInfo.senderId;
            EventManager.dispatchEvent(_loc2_);
         }
      }
   }
}

