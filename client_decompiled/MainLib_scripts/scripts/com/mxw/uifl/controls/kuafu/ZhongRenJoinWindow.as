package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.events.MouseEvent;
   
   public class ZhongRenJoinWindow extends UIWindow
   {
      
      private var _okBtn:MButton3;
      
      private var _cancelBtn:MButton3;
      
      private var _textField:TextArea2;
      
      public function ZhongRenJoinWindow()
      {
         super(280,150,true);
      }
      
      public function setData(param1:int) : void
      {
         var _loc2_:String = "";
         switch(param1)
         {
            case KuaFuManager.RANK_32QIANG:
               _loc2_ = LangUtil.get("ZHONGREN_SANSHIERQIANG");
               break;
            case KuaFuManager.RANK_16QIANG:
               _loc2_ = LangUtil.get("ZHONGREN_SHILIUQIANG");
               break;
            case KuaFuManager.RANK_8QIANG:
               _loc2_ = LangUtil.get("ZHONGREN_BAUQIANG");
               break;
            case KuaFuManager.RANK_4QIANG:
               _loc2_ = LangUtil.get("ZHONGREN_BANJUESHAI");
               break;
            case KuaFuManager.RANK_2QIANG:
               _loc2_ = LangUtil.get("ZHONGREN_JUESHAI");
         }
         this._textField.htmlText = CN.replaceString(LangUtil.get("ZHONGREN_JOIN_DESC"),_loc2_);
      }
      
      private function clickCancelHandler(param1:MouseEvent) : void
      {
         onCloseBtnClick(null);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("ZHONGREN_JOIN_TITLE");
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.paddingH = this._textField.paddingV = 8;
         this._textField.setPosition(_contentBg.x,_contentBg.y);
         this._textField.setSize(_contentBg.width,_contentBg.height);
         addChild(this._textField);
         this._okBtn = BaseUtil.getButton(LangUtil.get("COMMON_OK"));
         this._okBtn.x = 50;
         this._okBtn.y = _height - this._okBtn.height - UIConfig.BORDER_GAP;
         this._okBtn.addEventListener(MouseEvent.CLICK,this.clickOkHandler);
         addChild(this._okBtn);
         this._cancelBtn = BaseUtil.getButton(LangUtil.get("COMMON_CANCEL"));
         this._cancelBtn.x = _width - this._cancelBtn.width - 50;
         this._cancelBtn.y = this._okBtn.y;
         this._cancelBtn.addEventListener(MouseEvent.CLICK,this.clickCancelHandler);
         addChild(this._cancelBtn);
      }
      
      private function clickOkHandler(param1:MouseEvent) : void
      {
         API.client.requestWarWorldcup_registerPlayer();
         onCloseBtnClick(null);
      }
   }
}

