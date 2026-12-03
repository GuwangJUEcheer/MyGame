package com.mxw.uifl.controls.copy
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.MessageTipPane2;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class CopyFinishWindow extends MWindow
   {
      
      private var contentText:TextField;
      
      private var format:TextFormat;
      
      private var btn:MButton3;
      
      private var _coypId:int;
      
      public function CopyFinishWindow()
      {
         super();
         this.init();
      }
      
      private function onClickBtn(param1:MouseEvent) : void
      {
         if(this.btn.text == CN.COMMON_OK)
         {
            onCloseBtnClick(null);
         }
         else
         {
            if(API.dataCenter.isPackgeFull())
            {
               API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
               return;
            }
            API.client.requestCopy_gainPrize(this._coypId);
         }
      }
      
      public function drawLayout() : void
      {
         this.contentText.width = this.contentText.textWidth + 5;
         background.width = this.contentText.width + 20;
         this.contentText.x = background.x + (background.width - this.contentText.textWidth) / 2;
         this.contentText.y = 13;
         background.height = this.contentText.y + this.contentText.textHeight + this.btn.height + 16;
         this.btn.x = background.width - this.btn.width >> 1;
         this.btn.y = background.height - this.btn.height - 8;
      }
      
      private function init() : void
      {
         background = new MessageTipPane2_background();
         background.width = 268;
         background.height = 116;
         addChild(background);
         closeBtn = new MWindowCloseBtnF();
         closeBtn.x = Math.round(background.width - closeBtn.width - 5);
         closeBtn.y = 5;
         this.format = new TextFormat();
         this.format.leading = 3;
         this.format.color = 16777215;
         this.format.align = TextFormatAlign.CENTER;
         this.contentText = new TextField();
         this.contentText.width = background.width;
         this.contentText.y = 13;
         this.contentText.setTextFormat(this.format);
         this.contentText.defaultTextFormat = this.format;
         this.contentText.selectable = false;
         addChild(this.contentText);
         this.contentText.filters = BaseUtil.getGlowFilter();
         this.contentText.multiline = true;
         this.contentText.selectable = false;
         this.btn = new MButtonF();
         this.btn.text = CN.PRIZE_GET_BTN;
         this.btn.isScale9Grid = true;
         this.btn.isDelay = true;
         this.btn.x = background.width - this.btn.width >> 1;
         this.btn.y = 86;
         this.btn.addEventListener(MouseEvent.CLICK,this.onClickBtn);
         addChild(this.btn);
      }
      
      public function setTextData(param1:String, param2:String, param3:int) : void
      {
         this.contentText.htmlText = CN.replaceString(LangUtil.get("COPYFINISH_WINDOW_TEXT"),param1,param2);
         this._coypId = param3;
         if(param2 == null || param2 == "")
         {
            this.contentText.htmlText = CN.COPY_WU;
            this.btn.text = CN.COMMON_OK;
         }
         this.drawLayout();
      }
   }
}

