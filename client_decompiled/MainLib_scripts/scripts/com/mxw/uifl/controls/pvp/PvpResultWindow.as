package com.mxw.uifl.controls.pvp
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class PvpResultWindow extends MWindow
   {
      
      private var _okBtn:MButton3;
      
      private var _label:MLabel;
      
      private var _title:MovieClip;
      
      public function PvpResultWindow()
      {
         super();
         this.createChildren();
         isDrag = true;
      }
      
      private function updateLayout(param1:Event) : void
      {
         this._title.x = (background.width - this._title.width) / 2;
         this._title.y = this._label.y - this._title.height - 4;
      }
      
      private function createChildren() : void
      {
         background = new FamillyPopupWindowSkin();
         background.width = 545;
         background.height = 220;
         addChild(background);
         this._label = new MGlowLabel();
         this._label.width = background.width;
         this._label.setPosition(0,120);
         this._label.align = "center";
         this._label.adjustContent = false;
         addChild(this._label);
         this._okBtn = new MButtonF();
         this._okBtn.text = LangUtil.get("COMMON_OK");
         this._okBtn.x = (background.width - this._okBtn.width) / 2;
         this._okBtn.y = background.height - this._okBtn.height - 12;
         addChild(this._okBtn);
         this._okBtn.addEventListener(MouseEvent.CLICK,onCloseBtnClick);
      }
      
      public function onResult(param1:Boolean, param2:int) : void
      {
         var _loc3_:UISwfMovieClipAgent = null;
         if(Boolean(this._title) && Boolean(this._title.parent))
         {
            removeChild(this._title);
            this._title = null;
         }
         if(param1)
         {
            _loc3_ = new UISwfMovieClipAgent("UISwf_PvpUI_ShengLi",true);
         }
         else
         {
            _loc3_ = new UISwfMovieClipAgent("UISwf_PvpUI_ShiBai",true);
         }
         this._title = _loc3_.mcIgnoreLoading;
         if(_loc3_.content)
         {
            this.updateLayout(null);
         }
         else
         {
            this._title.addEventListener(Event.COMPLETE,this.updateLayout);
         }
         addChild(this._title);
         this._label.htmlText = CN.replaceString(LangUtil.get("PVP_JIANGLI"),"<font color=\'#00ff00\'>" + param2 + "</font>");
      }
   }
}

