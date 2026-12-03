package com.mxw.uifl.controls.pvp
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.events.MouseEvent;
   
   public class MuVsXiaoResultWindow extends UIWindow
   {
      
      private var _lingQuBtn:MButton3;
      
      private var _count:int;
      
      private var _label:MLabel;
      
      private var _gouYuItem:FormItem2;
      
      private var _lingDangItem:FormItem2;
      
      public function MuVsXiaoResultWindow()
      {
         super(418,148,false);
      }
      
      private function clickHandler(param1:MouseEvent) : void
      {
         onCloseBtnClick(null);
         if(this._count > 0)
         {
            API.client.requestMuyeVsXiao_getGain();
         }
      }
      
      public function on_muyevsxiao_prizePopup(param1:int, param2:int) : void
      {
         this._count = param2;
         var _loc3_:Object = ImgUtil.getImg(ImgType.Huodong,"pvp_warfield");
         _loc3_ = ObjectAccessor.getFromObject(_loc3_,["common","prize","0"]);
         if(!_loc3_)
         {
            return;
         }
         this._lingDangItem.contentText = CN.replaceString(LangUtil.get("MUVSXIAO_LINGDANG_CONTENT"),param2,StringTool.getItemString(param1));
         this._gouYuItem.contentText = CN.replaceString(LangUtil.get("MUVSXIAO_GOUYU_CONTENT"),param2 * _loc3_.quantity,StringTool.getItemString(_loc3_.itemId));
         if(param2 > 0)
         {
            this._lingQuBtn.text = LangUtil.get("PRIZE_GET_BTN");
         }
         else
         {
            this._lingQuBtn.text = CN.COMMON_OK;
         }
         this._lingQuBtn.x = (_width - this._lingQuBtn.width) / 2;
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("MUVSXIAO_TITLE");
         _contentBg = new MYellow_background();
         _contentBg.y = 38;
         _contentBg.x = UIConfig.CONTENT_GAP;
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - UIConfig.CONTENT_GAP - _contentBg.y;
         addChild(_contentBg);
         this._label = new MGlowLabel();
         this._label.color = UIConfig.UI_GREEN;
         this._label.setPosition(_contentBg.x + 10,_contentBg.y + 10);
         this._label.text = LangUtil.get("MUVSXIAO_LABEL");
         addChild(this._label);
         this._lingDangItem = BaseUtil.getFormItem(LangUtil.get("MUVSXIAO_LINGDANG_TITLE"),[UIConfig.UI_BLUE,UIConfig.UI_GREEN],[74,250],false);
         this._lingDangItem.setPosition(this._label.x + 14,this._label.y + 20);
         this._lingDangItem.titleLabel.align = "right";
         addChild(this._lingDangItem);
         this._gouYuItem = BaseUtil.getFormItem(LangUtil.get("MUVSXIAO_GOUYU_TITLE"),[UIConfig.UI_BLUE,UIConfig.UI_GREEN],[74,250],false);
         this._gouYuItem.setPosition(this._lingDangItem.x,this._lingDangItem.y + 20);
         this._gouYuItem.titleLabel.align = "right";
         addChild(this._gouYuItem);
         this._lingQuBtn = new MButtonF();
         this._lingQuBtn.isScale9Grid = true;
         this._lingQuBtn.y = _contentBg.y + _contentBg.height - this._lingQuBtn.height - UIConfig.BORDER_GAP;
         addChild(this._lingQuBtn);
         this._lingQuBtn.addEventListener(MouseEvent.CLICK,this.clickHandler);
      }
   }
}

