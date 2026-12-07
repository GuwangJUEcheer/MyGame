package com.mxw.uifl.controls.cell
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MButton;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import flash.display.DisplayObject;
   
   public class SelectedChannelCell extends MButton
   {
      
      public static const SELECTED_CHANNEL:String = "selectedChannel";
      
      public static const MAX_LIVE_NUM:int = 1200;
      
      public static const MAX_GOOD_NUM:int = 300;
      
      public static const MAX_FULL_NUM:int = 800;
      
      private var _stateLabel:MGlowLabel;
      
      private var _nameLabel:MGlowLabel = new MGlowLabel();
      
      public var channleIndex:int;
      
      private var _channelData:Object;
      
      private var _isKuaFu:Boolean;
      
      public function SelectedChannelCell()
      {
         this._nameLabel.adjustContent = false;
         this._nameLabel.align = "right";
         this._nameLabel.showTip = false;
         this._nameLabel.setPosition(2,2);
         this._nameLabel.color = 16577692;
         addChild(this._nameLabel);
         this._stateLabel = new MGlowLabel();
         this._stateLabel.adjustContent = false;
         this._stateLabel.showTip = false;
         this._stateLabel.y = this._nameLabel.y;
         this._stateLabel.color = 16577692;
         addChild(this._stateLabel);
         super();
         upTextColor = overTextColor = downTextColor = 16577692;
         disabledTextColor = 7434344;
      }
      
      public function set kuaFuData(param1:Object) : void
      {
         this._nameLabel.width = 92;
         this._stateLabel.width = 70;
         this._stateLabel.x = this._nameLabel.x + this._nameLabel.width + 10;
         this._isKuaFu = true;
         this._channelData = param1;
         var _loc2_:String = LangUtil.get("KUAFU_SERVER_NAME");
         if(this.channleIndex < 10)
         {
            _loc2_ = _loc2_ + " 0" + this.channleIndex;
         }
         else
         {
            _loc2_ = _loc2_ + " " + this.channleIndex;
         }
         this._nameLabel.text = _loc2_;
         if(this._channelData is int)
         {
            this.useHandCursor = this.enabled = false;
            this._stateLabel.htmlText = "<font color=\'#717068\'>" + LangUtil.get("KUAFU_WEIHU") + "</font>";
            return;
         }
         this.useHandCursor = this.enabled = true;
         if(this._channelData.load / this._channelData.maxLoad <= 0.7)
         {
            this._stateLabel.htmlText = "<font color=\'#00ff00\'>" + CN.CHANG_TONG + "</font>";
         }
         else if(this._channelData.load / this._channelData.maxLoad <= 0.99)
         {
            this._stateLabel.htmlText = "<font color=\'#ff9100\'>" + CN.LIANG_HAO + "</font>";
         }
         else
         {
            this._stateLabel.htmlText = "<font color=\'#ff0000\'>" + CN.BAO_MAN + "</font>";
         }
      }
      
      public function set channelData(param1:Object) : void
      {
         var _loc2_:int = 0;
         this._nameLabel.width = 70;
         this._stateLabel.width = 105;
         this._stateLabel.x = this._nameLabel.x + this._nameLabel.width + 34;
         this._isKuaFu = false;
         this._channelData = param1;
         if(this._channelData is int)
         {
            this.enabled = false;
            this.useHandCursor = false;
            this._nameLabel.text = this.channleIndex + LangUtil.get("COMMON_XIAN");
            this._stateLabel.htmlText = "<font color=\'#717068\'>" + CN.WEI_KAI_TONG + "</font>";
         }
         else
         {
            this.enabled = true;
            this.useHandCursor = true;
            _loc2_ = int(this._channelData.load);
            this._nameLabel.text = this._channelData.name;
            if(_loc2_ < SelectedChannelCell.MAX_GOOD_NUM)
            {
               this._stateLabel.htmlText = "<font color=\'#00ff00\'>" + CN.CHANG_TONG + "</font>";
            }
            else if(_loc2_ < SelectedChannelCell.MAX_FULL_NUM)
            {
               this._stateLabel.htmlText = "<font color=\'#ff9100\'>" + CN.LIANG_HAO + "</font>";
            }
            else
            {
               this._stateLabel.htmlText = "<font color=\'#ff0000\'>" + CN.BAO_MAN + "</font>";
            }
         }
      }
      
      public function get channelData() : Object
      {
         return this._channelData;
      }
      
      override protected function drawState() : void
      {
         var _loc2_:DisplayObject = null;
         if(_enabled)
         {
            this._nameLabel.color = 16577692;
            addEvent();
         }
         else
         {
            this._nameLabel.color = 7434344;
            removeEvent();
         }
         var _loc1_:String = enabled ? state : STATE_DISABLED;
         if(!this._isKuaFu && tf != null)
         {
            tf.textColor = textColors[_loc1_];
         }
         if(_selected)
         {
            _loc1_ = "selected" + _loc1_.substr(0,1).toUpperCase() + _loc1_.substr(1);
         }
         for each(_loc2_ in backs)
         {
            if(contains(_loc2_))
            {
               removeChild(_loc2_);
            }
         }
         if(backs[_loc1_])
         {
            addChildAt(backs[_loc1_] as DisplayObject,0);
         }
      }
   }
}

