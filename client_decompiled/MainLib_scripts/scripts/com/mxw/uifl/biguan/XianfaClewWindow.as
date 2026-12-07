package com.mxw.uifl.biguan
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseLoading;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   
   public class XianfaClewWindow extends MWindow
   {
      
      private var btn:MButton3;
      
      private var background3:Sprite;
      
      private var background2:Sprite;
      
      private var _charWidth:int = 250;
      
      private var tf:TextField;
      
      private var _line:Sprite;
      
      private var _char:ByteArrayImage;
      
      private var data:Object;
      
      private var _charHeight:int = 245;
      
      public function XianfaClewWindow()
      {
         super();
         this.createUi();
      }
      
      private function onClickBtn(param1:MouseEvent) : void
      {
         if(API.dataCenter.cashMoney < this.data.cash)
         {
            API.ui.addNotice(LangUtil.get("XIANFA_CLEW_WINDOW_NOTICE_1"));
         }
         else
         {
            API.client.requestXianFa_buy();
         }
      }
      
      private function setBtnEnabled() : void
      {
         this.btn.enabled = API.dataCenter.cashMoney >= this.data.cash;
      }
      
      private function setTextField() : void
      {
         this.tf.htmlText = CN.replaceString(LangUtil.get("XIANFA_CLEW_WINDOW_TFSAY"),this.data.cash,this.data.zq);
      }
      
      private function charComplete(param1:Event) : void
      {
         BaseLoading.hideLoading(this);
      }
      
      private function createUi() : void
      {
         background = new MWindowSmall_background();
         background.width = 269;
         background.height = 383;
         addChild(background);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         titleTextField = new TextField();
         addChild(titleTextField);
         titleTextFieldY = 0;
         title = LangUtil.get("XIANFA_CLEW_WINDOW_TITLE");
         closeBtn.y = 4;
         BaseLoading.showLoading(this,this._charWidth,this._charHeight,new Point());
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 30;
         this.background2.width = background.width - 12;
         this.background2.height = background.height - 62;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 11;
         this.background3.y = this.background2.y + 5;
         this.background3.width = this.background2.width - 6;
         this.background3.height = this._charHeight;
         addChild(this.background3);
         BaseLoading.showLoading(this,this._charWidth,this._charHeight,new Point(this.background3.x,this.background3.y));
         var _loc1_:Object = ImgUtil.getImg(ImgType.UIBmp,"XianfaJinghua");
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,["background","value"]);
         this._char = new ByteArrayImage();
         this._char.data = _loc2_;
         this.background3.addChild(this._char);
         if(this._char.imgReady)
         {
            BaseLoading.hideLoading(this);
         }
         else
         {
            this._char.addEventListener(Event.COMPLETE,this.charComplete,false,0,true);
         }
         this._line = new LineHPicF();
         this._line.x = this.background3.x;
         this._line.y = this.background3.y + this.background3.height + 7;
         this._line.width = this.background3.width;
         this._line.height = 2;
         addChild(this._line);
         this.tf = new TextField();
         this.tf.wordWrap = this.tf.multiline = true;
         this.tf.selectable = false;
         this.tf.filters = BaseUtil.getGlowFilter();
         this.tf.width = this.background3.width;
         this.tf.height = 60;
         this.tf.x = this.background3.x + 2;
         this.tf.y = this._line.y + this._line.height + 5;
         addChild(this.tf);
         this.btn = new MButtonF();
         this.btn.x = (background.width - this.btn.width) / 2;
         this.btn.y = this.background2.y + this.background2.height + 5;
         this.btn.width = 55;
         this.btn.text = LangUtil.get("YUELI_SHENFU_SHIYONG");
         this.btn.addEventListener(MouseEvent.CLICK,this.onClickBtn);
         this.btn.isDelay = true;
         addChild(this.btn);
      }
      
      public function setData(param1:Object) : void
      {
         this.data = param1;
         this.setTextField();
      }
   }
}

