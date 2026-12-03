package com.mxw.uifl.controls.spousal
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class WeddingWindow extends MWindow
   {
      
      private var cancelBtn:MButton3;
      
      private var wifeName:MLabel;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var hubbyHead:Sprite;
      
      private var wifeHead:Sprite;
      
      private var medianTf:MLabel;
      
      private var upTfBox:Box;
      
      private var heartTf:TextField;
      
      private var okBtn:MButton3;
      
      private var descTf:TextField;
      
      private var upTf:TextField;
      
      private var downTf:MLabel;
      
      private var hubbyName:MLabel;
      
      private var descBox:Box;
      
      public function WeddingWindow()
      {
         super();
         this.newBackground();
         this.newCharInfo();
         this.newTextField();
         this.newBtn();
         this.dolayout();
      }
      
      private function setIHeadIcon() : void
      {
         var _loc1_:PortraitHead = null;
         if(API.dataCenter.stats.face > 0)
         {
            _loc1_ = new PortraitHead(true,this.hubbyHead.width - 5,this.hubbyHead.height - 5,PortraitHead.TYPE_CHAR);
            _loc1_.skin = API.dataCenter.stats.face;
            if(_loc1_)
            {
               _loc1_.x = this.hubbyHead.width - _loc1_.width >> 1;
               _loc1_.y = this.hubbyHead.height - _loc1_.height >> 1;
               this.hubbyHead.addChild(_loc1_);
            }
         }
      }
      
      private function newTextField() : void
      {
         this.upTfBox = new Box();
         this.upTfBox.setSize(240,40);
         addChild(this.upTfBox);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.CENTER;
         this.upTf = new TextField();
         this.upTf.width = 236;
         this.upTf.height = 40;
         this.upTf.setTextFormat(_loc1_);
         this.upTf.defaultTextFormat = _loc1_;
         this.upTf.wordWrap = this.upTf.multiline = true;
         this.upTf.mouseEnabled = this.upTf.selectable = false;
         this.upTf.filters = BaseUtil.getGlowFilter();
         this.upTfBox.addContentChild(this.upTf);
         this.medianTf = BaseUtil.getLabel("",16777215,true);
         this.medianTf.adjustContent = false;
         this.medianTf.width = this.background2.width;
         this.medianTf.htmlText = LangUtil.get("WEDDING_WINDOW_QING_ZUDUI_WODEPEIOU");
         this.medianTf.height = 20;
         addChild(this.medianTf);
         this.downTf = BaseUtil.getLabel("",16777215,true);
         this.downTf.adjustContent = false;
         this.downTf.width = this.background3.width - 10;
         this.downTf.height = 20;
         this.downTf.htmlText = LangUtil.get("WEDDING_WINDOW_JUBAN_HUNLI");
         addChild(this.downTf);
         this.descBox = new Box();
         this.descBox.setSize(this.background2.width,264);
         addChild(this.descBox);
         this.descTf = new TextField();
         this.descTf.mouseEnabled = this.descTf.selectable = false;
         this.descTf.wordWrap = this.descTf.multiline = true;
         this.descTf.width = this.background2.width;
         this.descTf.filters = BaseUtil.getGlowFilter();
         this.descTf.htmlText = LangUtil.get("WEDDING_WINDOW_TF_DESC");
         this.descTf.height = this.descTf.textHeight + 6;
         this.descBox.addContentChild(this.descTf);
      }
      
      private function dolayout() : void
      {
         this.hubbyName.y = this.wifeName.y = this.background2.y + 2;
         this.hubbyHead.x = this.background2.x + 87;
         this.wifeHead.x = this.hubbyHead.x + this.hubbyHead.width + 58;
         this.hubbyHead.y = this.wifeHead.y = this.hubbyName.y + this.hubbyName.height + 3;
         this.heartTf.x = this.hubbyHead.x + this.hubbyHead.width + (this.wifeHead.x - this.hubbyHead.x - this.hubbyHead.width - this.heartTf.textWidth) / 2;
         this.heartTf.y = this.hubbyHead.y + (this.hubbyHead.height - this.heartTf.textHeight) / 2;
         this.hubbyName.x = this.hubbyHead.x + (this.hubbyHead.width - this.hubbyName.textWidth) / 2;
         this.wifeName.x = this.wifeHead.x + (this.wifeHead.width - this.wifeName.textWidth) / 2;
         this.upTfBox.x = this.background2.x + (this.background2.width - this.upTf.textWidth) / 2;
         this.upTfBox.y = this.hubbyHead.y + this.hubbyHead.height + 4;
         this.medianTf.x = this.background2.x + 11;
         this.medianTf.y = this.upTfBox.y + this.upTfBox.height + 2;
         this.background3.y = this.medianTf.y + this.medianTf.height;
         this.background3.height = this.descTf.textHeight + 28;
         this.background2.height = this.background3.y + this.background3.height - 36;
         this.downTf.x = this.background3.x + 5;
         this.downTf.y = this.background3.y + 4;
         this.descBox.x = this.downTf.x;
         this.descBox.y = this.downTf.y + this.downTf.height - 4;
         this.okBtn.x = this.background2.x + (this.background2.width - this.okBtn.width - this.cancelBtn.width) / 3;
         this.cancelBtn.x = this.okBtn.x + this.okBtn.width + (this.background2.width - this.okBtn.width - this.cancelBtn.width) / 3;
         this.okBtn.y = this.cancelBtn.y = this.background2.y + this.background2.height + 4;
         background.height = this.okBtn.y + this.okBtn.height + 4;
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(null);
      }
      
      private function newCharInfo() : void
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.size = 40;
         _loc1_.font = "宋体";
         _loc1_.color = 16711680;
         this.heartTf = new TextField();
         this.heartTf.autoSize = TextFieldAutoSize.CENTER;
         this.heartTf.mouseEnabled = this.heartTf.selectable = false;
         this.heartTf.setTextFormat(_loc1_);
         this.heartTf.defaultTextFormat = _loc1_;
         this.heartTf.htmlText = "<font color=\'#ff0000\' size=\'40\'>❤</font>";
         this.heartTf.filters = BaseUtil.getGlowFilter();
         addChild(this.heartTf);
         this.wifeName = BaseUtil.getLabel("",16777215,true);
         this.wifeName.adjustContent = false;
         this.wifeName.width = 120;
         this.wifeName.height = 20;
         addChild(this.wifeName);
         this.hubbyName = BaseUtil.getLabel("",16777215,true);
         this.hubbyName.adjustContent = false;
         this.hubbyName.width = 120;
         this.hubbyName.height = 20;
         addChild(this.hubbyName);
         this.wifeHead = new MGrid_background();
         this.wifeHead.width = this.wifeHead.height = 54;
         addChild(this.wifeHead);
         this.hubbyHead = new MGrid_background();
         this.hubbyHead.width = this.hubbyHead.height = 54;
         addChild(this.hubbyHead);
      }
      
      private function setOtherHeadIcon() : void
      {
         var _loc1_:PortraitHead = null;
         if(WeddingWindowController.getInstance().Data.face > 0)
         {
            _loc1_ = new PortraitHead(true,this.wifeHead.width - 5,this.wifeHead.height - 5,PortraitHead.TYPE_CHAR);
            _loc1_.skin = WeddingWindowController.getInstance().Data.face;
            if(_loc1_)
            {
               _loc1_.x = this.wifeHead.width - _loc1_.width >> 1;
               _loc1_.y = this.wifeHead.height - _loc1_.height >> 1;
               this.wifeHead.addChild(_loc1_);
            }
         }
      }
      
      private function newBtn() : void
      {
         this.okBtn = new MButtonF();
         this.okBtn.width = UIConfig.btn_width_two;
         this.okBtn.text = LangUtil.get("COMMON_OK");
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onClickOkBtn,false,0,true);
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = LangUtil.get("DIALOG_BTN_STOP_DIALOG");
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn,false,0,true);
         addChild(this.cancelBtn);
      }
      
      public function setData() : void
      {
         this.setIHeadIcon();
         this.setOtherHeadIcon();
         this.hubbyName.htmlText = "<font color=\"#ffff00\">" + API.dataCenter.stats.name + "</font>";
         this.wifeName.htmlText = "<font color=\"#ffff00\">" + WeddingWindowController.getInstance().Data.name + "</font>";
         this.hubbyName.x = this.hubbyHead.x + (this.hubbyHead.width - this.hubbyName.textWidth) / 2;
         this.wifeName.x = this.wifeHead.x + (this.wifeHead.width - this.wifeName.textWidth) / 2;
         this.upTf.htmlText = CN.replaceString(LangUtil.get("WEDDING_WINDOW_GONGXI_NI"),WeddingWindowController.getInstance().Data.name);
         this.upTfBox.invalidateLayout();
         this.upTfBox.x = this.heartTf.x + (this.heartTf.textWidth - this.upTf.textWidth) / 2;
      }
      
      private function newBackground() : void
      {
         background = new MWindow_background();
         background.width = 352;
         background.height = 440;
         addChild(background);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 40;
         this.background2.width = background.width - 12;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = this.background2.x + 5;
         this.background3.width = this.background2.width - 10;
         addChild(this.background3);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         title = LangUtil.get("WEDDING_WINDOW_TITLE");
      }
      
      private function onClickOkBtn(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(null);
      }
   }
}

