package com.mxw.uifl.controls.marry
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class MarryZengHuaCell extends Sprite
   {
      
      private var _countLabel:MLabel;
      
      private var _gridBg:DisplayObject;
      
      private var _info:TextArea2;
      
      private var _button:MButton3;
      
      private var _buyBtn:MButton3;
      
      private var _icon:DisplayObject;
      
      public var zengHuaFunc:Function;
      
      private var _flowerid:int;
      
      private var _bg:DisplayObject;
      
      public var flowerNum:int;
      
      public function MarryZengHuaCell()
      {
         super();
         this._bg = new MPane_background();
         addChild(this._bg);
         this._bg.width = 180;
         this._bg.height = 80;
         this._gridBg = new MGrid_background();
         addChild(this._gridBg);
         this._gridBg.x = UIConfig.CONTENT_GAP;
         this._gridBg.y = UIConfig.CONTENT_GAP;
         this._button = new MButtonF();
         addChild(this._button);
         this._button.text = LangUtil.get("ZENGHUA_BUTTON_TXT");
         this._button.addEventListener(MouseEvent.CLICK,this.zengHuaHandler);
         this._button.width = UIConfig.btn_width_two;
         this._button.x = this._gridBg.x + 2;
         this._button.y = this._gridBg.y + this._gridBg.height + 2;
         this._info = new TextArea2();
         this._info.adjustContent = false;
         this._info.hasGlow = true;
         this._info.paddingH = 0;
         this._info.leading = 4;
         this._info.setPosition(this._gridBg.x + this._gridBg.width,this._gridBg.y - 4);
         this._info.setSize(130,75);
         addChild(this._info);
         this._countLabel = new MGlowLabel();
         this._countLabel.adjustContent = false;
         this._countLabel.width = 40;
         this._countLabel.color = 16777215;
         this._countLabel.setPosition(this._gridBg.x + 2,this._gridBg.y + 22);
         this._countLabel.align = "right";
         addChild(this._countLabel);
         this._buyBtn = new MButtonF();
         addChild(this._buyBtn);
         this._buyBtn.text = LangUtil.get("SHOP_BUY");
         this._buyBtn.addEventListener(MouseEvent.CLICK,this.openBuyHandler);
         this._buyBtn.width = UIConfig.btn_width_two;
         this._buyBtn.x = this._bg.x + this._bg.width - this._buyBtn.width - 20;
         this._buyBtn.y = this._gridBg.y + this._gridBg.height + 2;
         this.updateView(0,0,0,0,0);
      }
      
      private function openBuyHandler(param1:MouseEvent) : void
      {
         API.client.requestCashItemInfo(this._flowerid,0);
      }
      
      public function updateView(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         this._flowerid = param1;
         this.flowerNum = param2;
         var _loc6_:String = "";
         if(param1 > 0)
         {
            if(this._icon)
            {
               removeChild(this._icon);
            }
            this._icon = PicTool.getItemPic(param1,PicTool.ICON);
            addChildAt(this._icon,2);
            this._icon.x = this._gridBg.x + 2;
            this._icon.y = this._gridBg.y + 2;
            if(param2 > 1 && param1 != MarryTableManager.getInstance().rosebuleid)
            {
               this._countLabel.text = param2 + "";
               this._countLabel.visible = true;
               _loc6_ = LangUtil.get("BUYEQP_WINDOW_UNIT");
            }
            else
            {
               this._countLabel.visible = false;
               _loc6_ = LangUtil.get("CHARACTOR_GOLD_COIN");
            }
         }
         if(param1 == MarryTableManager.getInstance().rosebuleid)
         {
            this._buyBtn.visible = true;
            this._info.htmlText = CN.replaceString(LangUtil.get("ZENGHUA_YAOJI_DESC_TEXT"),param5);
         }
         else
         {
            this._buyBtn.visible = false;
            this._info.htmlText = "<font color=\'#ffffff\'>" + CN.replaceString(LangUtil.get("ZENGHUA_DESC_TEXT"),param2,param5,param3,param4) + _loc6_ + "</font>";
         }
      }
      
      public function set zengHuaBtnEnable(param1:Boolean) : void
      {
         if(this._button.enabled != param1)
         {
            this._button.enabled = param1;
         }
      }
      
      public function destory() : void
      {
         this._button.removeEventListener(MouseEvent.CLICK,this.zengHuaHandler);
         this._buyBtn.removeEventListener(MouseEvent.CLICK,this.openBuyHandler);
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
      
      public function set buyBtnEnable(param1:Boolean) : void
      {
         if(this._buyBtn.enabled != param1)
         {
            this._buyBtn.enabled = param1;
         }
      }
      
      private function zengHuaHandler(param1:MouseEvent) : void
      {
         this.zengHuaFunc(this.flowerNum);
      }
   }
}

