package com.mxw.uifl.controls.familly
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.controls.component.LeafBorder;
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   
   public class FamillyUpgradeWindow extends UIWindow
   {
      
      private var _textArea:TextArea2;
      
      private var _okBtn:MButton3;
      
      private var _cancelBtn:MButton3;
      
      private var _configure:Object;
      
      private var _borderSkin:LeafBorder;
      
      private var _item:Object;
      
      public function FamillyUpgradeWindow()
      {
         super(178,270,true);
      }
      
      public function sureToUpgrade(param1:Object) : void
      {
         API.client.requestBanghuiUpgradeFlag(0,0);
         onCloseBtnClick(null);
      }
      
      private function clickOkBtnHandler(param1:MouseEvent) : void
      {
         FamillyPopUpWindow.popUpWindow(CN.FAMILLY_UPGRADE_WINDOW_SHENGJI_OK,null,this.sureToUpgrade,CN.FAMILLY_UPGRADE_WINDOW_SHENGJI);
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:String = null;
         this._configure = param1;
         this._item = ObjectAccessor.getFromObject(this._configure,"item");
         if(this._configure)
         {
            _loc2_ = CN.FAMILLY_UPGRADE_WINDOW_DESC_TANPLATE.replace("☆",this._configure.money + "");
            _loc2_ = _loc2_.replace("●",this._item[0].count + "");
            _loc2_ = _loc2_.replace("◇",this._item[1].count + "");
            _loc2_ = _loc2_.replace("◆",this._item[2].count + "");
            _loc2_ = _loc2_.replace("★",this._item[3].count + "");
            this._okBtn.enabled = true;
         }
         else
         {
            _loc2_ = CN.FAMILLY_UPGRADE_WINDOW_DESC_TANPLATE.replace("☆"," ");
            _loc2_ = _loc2_.replace("●"," ");
            _loc2_ = _loc2_.replace("◇"," ");
            _loc2_ = _loc2_.replace("◆"," ");
            _loc2_ = _loc2_.replace("★"," ");
            this._okBtn.enabled = false;
         }
         this._textArea.htmlText = _loc2_;
      }
      
      private function clickCancelBtnHandler(param1:MouseEvent) : void
      {
         onCloseBtnClick(null);
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         super.createChildren();
         title = LangUtil.get("FAMILLY__WINDOW_SHENGJI");
         this._borderSkin = new LeafBorder(20);
         this._borderSkin.setSize(_contentBg.width - UIConfig.BORDER_GAP * 2,_contentBg.height - UIConfig.BORDER_GAP * 2 - 14);
         this._borderSkin.setPosition(_contentBg.x + UIConfig.BORDER_GAP,_contentBg.y + UIConfig.BORDER_GAP + 14);
         addChild(this._borderSkin);
         this._borderSkin.labelText = LangUtilUI.get("UI_53");
         this._textArea = new TextArea2();
         this._textArea.paddingBottom = this._textArea.paddingLeft = this._textArea.paddingRight = this._textArea.paddingTop = UIConfig.CONTENT_GAP;
         this._textArea.setPosition(this._borderSkin.x,this._borderSkin.y);
         this._textArea.setSize(this._borderSkin.width,this._borderSkin.height);
         this._textArea.hasGlow = true;
         addChild(this._textArea);
         this._textArea.htmlText = CN.FAMILLY_UPGRADE_WINDOW_DESC_TANPLATE;
         _loc1_ = new LineHPicF();
         _loc1_.width = this._borderSkin.width - UIConfig.BORDER_GAP * 2;
         _loc1_.x = this._borderSkin.x + UIConfig.BORDER_GAP;
         _loc1_.y = this._textArea.y + 92;
         addChild(_loc1_);
         this._okBtn = new MButtonF();
         this._okBtn.width = UIConfig.btn_width_two;
         this._okBtn.text = CN.COMMON_OK;
         this._okBtn.x = 40;
         this._okBtn.y = _height - this._okBtn.height - UIConfig.BORDER_GAP;
         addChild(this._okBtn);
         this._okBtn.isDelay = true;
         this._okBtn.addEventListener(MouseEvent.CLICK,this.clickOkBtnHandler,false,0,true);
         this._cancelBtn = new MButtonF();
         this._cancelBtn.width = UIConfig.btn_width_two;
         this._cancelBtn.text = CN.COMMON_CANCEL;
         this._cancelBtn.x = _width - this._cancelBtn.width - 40;
         this._cancelBtn.y = this._okBtn.y;
         addChild(this._cancelBtn);
         this._cancelBtn.addEventListener(MouseEvent.CLICK,this.clickCancelBtnHandler,false,0,true);
      }
   }
}

