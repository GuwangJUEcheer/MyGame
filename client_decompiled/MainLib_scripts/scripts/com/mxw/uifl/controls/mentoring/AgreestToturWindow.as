package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.controls.friends.ShituListManage;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.text.TextField;
   
   public class AgreestToturWindow extends MWindow
   {
      
      public static const TYPE_PRENTICE:int = 1;
      
      public static const TYPE_TEACHER:int = 2;
      
      private var _okBtn:MButton3;
      
      private var _cancelBtn:MButton3;
      
      private var _data:Object;
      
      private var _bg2:Sprite;
      
      private var _tf:TextField;
      
      private var _type:int;
      
      public function AgreestToturWindow()
      {
         super();
         this.init();
      }
      
      private function onLink(param1:TextEvent) : void
      {
         var _loc2_:Array = param1.text.split("|");
         if(_loc2_.length > 1)
         {
            switch(int(_loc2_[0]))
            {
               case TYPE_PRENTICE:
                  API.ui.clickCharacter(this._data.charId);
                  break;
               case TYPE_TEACHER:
                  API.ui.clickCharacter(this._data.charId);
            }
         }
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         switch(this._type)
         {
            case TYPE_PRENTICE:
               API.client.Tutor_requestRefuseTutor(this._data.charId);
               break;
            case TYPE_TEACHER:
               API.client.Tutor_requestRefuseStudent(this._data.charId);
         }
         this.onCloseBtnClick(null);
         delete ShituListManage.totalTutorWindow[this._data.charId];
         ShituListManage.setLocationCenter();
      }
      
      public function setData(param1:Object, param2:int) : void
      {
         this._data = param1;
         this._type = param2;
         var _loc3_:String = "";
         switch(this._type)
         {
            case TYPE_PRENTICE:
               _loc3_ = "<font color=\"#00ff00\">" + "<a href=\"event:" + this._type + "|" + param1.charId + "\">" + CN.replaceString(LangUtil.get("AGREESTTOUR_WINDOW_NOTICE1"),param1.name) + "</font>";
               break;
            case TYPE_TEACHER:
               _loc3_ = "<font color=\"#00ff00\"><a href=\"event:" + this._type + "|" + param1.charId + "\">" + CN.replaceString(LangUtil.get("AGREESTTOUR_WINDOW_NOTICE2"),param1.name) + "</font>";
         }
         this._tf.htmlText = _loc3_;
         this.dolayout();
      }
      
      private function init() : void
      {
         background = new MDilog_bgSkin();
         background.width = 302;
         background.height = 128;
         addChild(background);
         this._bg2 = new MYellow_background();
         this._bg2.x = this._bg2.y = 6;
         this._bg2.width = 283;
         this._bg2.height = 80;
         addChild(this._bg2);
         this._tf = new TextField();
         this._tf.selectable = false;
         this._tf.height = 20;
         this._tf.addEventListener(TextEvent.LINK,this.onLink);
         addChild(this._tf);
         this._okBtn = new MButtonF();
         this._okBtn.isScale9Grid = false;
         this._okBtn.width = UIConfig.btn_width_two;
         this._okBtn.text = CN.COMMON_OK;
         this._okBtn.addEventListener(MouseEvent.CLICK,this.onClickOkBtn,false,0,true);
         addChild(this._okBtn);
         this._cancelBtn = new MButtonF();
         this._cancelBtn.isScale9Grid = false;
         this._cancelBtn.width = UIConfig.btn_width_two;
         this._cancelBtn.text = CN.COMMON_CANCEL;
         this._cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn,false,0,true);
         addChild(this._cancelBtn);
      }
      
      private function dolayout() : void
      {
         this._tf.width = this._tf.textWidth + 6;
         this._bg2.width = this._tf.width + 20;
         background.width = this._bg2.width + 20;
         this._tf.x = this._bg2.x + (this._bg2.width - this._tf.width) / 2;
         this._tf.y = this._bg2.y + (this._bg2.height - this._tf.height) / 2;
         this._okBtn.x = this._bg2.x + (this._bg2.width - 2 * this._okBtn.width) / 3;
         this._okBtn.y = this._bg2.y + this._bg2.height + 5;
         this._cancelBtn.x = this._okBtn.x + this._okBtn.width + (this._bg2.width - 2 * this._okBtn.width) / 3;
         this._cancelBtn.y = this._okBtn.y;
      }
      
      private function onClickOkBtn(param1:MouseEvent) : void
      {
         switch(this._type)
         {
            case TYPE_PRENTICE:
               API.client.Tutor_requestAcceptTutor(this._data.charId);
               break;
            case TYPE_TEACHER:
               API.client.Tutor_requestAcceptStudent(this._data.charId);
         }
         this.onCloseBtnClick(null);
         delete ShituListManage.totalTutorWindow[this._data.charId];
         ShituListManage.setLocationCenter();
      }
   }
}

