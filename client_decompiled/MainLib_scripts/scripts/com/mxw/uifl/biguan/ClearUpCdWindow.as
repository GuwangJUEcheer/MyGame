package com.mxw.uifl.biguan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class ClearUpCdWindow extends MWindow
   {
      
      private var cancelBtn:MButton3;
      
      private var checkBox:MCheckBox;
      
      private var okBtn:MButton3;
      
      private var yuanbaoCount:int;
      
      private var tf:TextField;
      
      private var distanceLeft:int = 40;
      
      public function ClearUpCdWindow()
      {
         super();
         this.init();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.yuanbaoCount = 0;
         if(this.parent)
         {
            PopUpMananger.removeWindow(this);
         }
      }
      
      private function onCancelBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      private function onClickCheckBox(param1:MouseEvent) : void
      {
         UIConfig.isclearCd_clew = true;
      }
      
      override public function initWindow() : void
      {
         this.yuanbaoCount = UIConfig.clearCd_yuanbaoCount;
         this.setData();
      }
      
      private function onRefreshBtn(param1:MouseEvent) : void
      {
         API.client.requestXiuXing_clearCooldown();
         this.onCloseBtnClick(null);
      }
      
      private function init() : void
      {
         var _loc1_:Sprite = null;
         background = new MDilog_bgSkin();
         background.width = 274;
         background.height = 128;
         addChild(background);
         isRespondESCKey = false;
         _loc1_ = new Dialog_contentSkin();
         _loc1_.x = 6;
         _loc1_.y = 5;
         _loc1_.width = background.width - 18;
         _loc1_.height = 80;
         addChild(_loc1_);
         this.tf = new TextField();
         this.tf.selectable = this.tf.mouseEnabled = false;
         this.tf.mouseWheelEnabled = false;
         this.tf.filters = BaseUtil.getGlowFilter();
         this.tf.autoSize = TextFieldAutoSize.CENTER;
         this.tf.x = 0;
         this.tf.y = 20;
         this.tf.width = background.width;
         this.tf.height = 20;
         this.tf.htmlText = CN.replaceString(CN.CLEAR_UP_CD_WINDOW_NEED_COIN,this.yuanbaoCount);
         addChild(this.tf);
         this.checkBox = new MCheckBoxF();
         this.checkBox.isScale9Grid = true;
         this.checkBox.text = CN.CLEAR_UP_CD_WINDOW_TISHI;
         this.checkBox.x = (background.width - this.checkBox.width) / 2;
         this.checkBox.y = this.tf.y + this.tf.height + 4;
         this.checkBox.addEventListener(MouseEvent.MOUSE_UP,this.onClickCheckBox);
         addChild(this.checkBox);
         this.okBtn = new MButtonF();
         this.okBtn.isScale9Grid = true;
         this.okBtn.x = this.distanceLeft;
         this.okBtn.y = _loc1_.y + _loc1_.height + 6;
         this.okBtn.text = CN.COMMON_OK;
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onRefreshBtn,false,0,true);
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.isScale9Grid = true;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         this.cancelBtn.x = background.width - this.cancelBtn.width - this.distanceLeft;
         this.cancelBtn.y = this.okBtn.y;
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onCancelBtn,false,0,true);
         addChild(this.cancelBtn);
      }
      
      public function setData() : void
      {
         this.tf.htmlText = CN.replaceString(CN.CLEAR_UP_CD_WINDOW_NEED_COIN,this.yuanbaoCount);
      }
   }
}

