package com.mxw.uifl.controls.husong
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.events.MouseEvent;
   
   public class HuSongNoticeWindow extends UIWindow
   {
      
      private var _button:MButton3;
      
      private var _info:TextArea2;
      
      public function HuSongNoticeWindow()
      {
         super(300,170,true);
         title = LangUtil.get("HUSONG_WINDOW_TITLE");
      }
      
      private function goQuestHandler(param1:MouseEvent) : void
      {
         HuSongQuestManager.getInstance().showHuSongNoticeWindow();
         HuSongQuestManager.getInstance().gotoStartQuestNpcPoint();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.destroy();
         super.onCloseBtnClick(param1);
      }
      
      public function destroy() : void
      {
         if(this._button)
         {
            this._button.removeEventListener(MouseEvent.CLICK,this.goQuestHandler);
            removeChild(this._button);
            this._button = null;
         }
         if(this._info)
         {
            removeChild(this._info);
            this._info = null;
         }
      }
      
      override protected function createChildren() : void
      {
         setContentBgPos(UIConfig.CONTENT_GAP,30);
         this._info = new TextArea2();
         this._info.adjustContent = false;
         this._info.hasGlow = true;
         this._info.paddingH = 0;
         this._info.leading = 4;
         this._info.setSize(_contentBg.width - 2 * UIConfig.TEXT_GAP,_contentBg.height - 30);
         this._info.algin = "center";
         this._info.setPosition((_width - _contentBg.width) / 2 + UIConfig.TEXT_GAP,_contentBg.y + 20);
         this._info.htmlText = LangUtil.get("HUSONG_DOUBLE_INFO_TEXT");
         addChild(this._info);
         this._button = new MButtonF();
         addChild(this._button);
         this._button.text = LangUtil.get("HUSONG_DOUBLE_BTN_TXT");
         this._button.addEventListener(MouseEvent.CLICK,this.goQuestHandler);
         this._button.width = UIConfig.btn_width_four;
         this._button.x = (_width - this._button.width) / 2;
         this._button.y = _height - this._button.height - 10;
      }
   }
}

