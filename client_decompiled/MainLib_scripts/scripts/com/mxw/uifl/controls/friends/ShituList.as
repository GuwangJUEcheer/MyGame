package com.mxw.uifl.controls.friends
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class ShituList extends Sprite
   {
      
      public static var LIMIT_LEVEL:int = 60;
      
      public static const TYPE_PRENTICE:int = -1;
      
      public static const TYPE_TEACHER:int = -2;
      
      private var _okBtn:MButton3;
      
      private var _cancelBtn:MButton3;
      
      private var _listGird:FriendGird;
      
      private var _label:MLabel;
      
      private var _type:int;
      
      private var _btn:MButton3;
      
      public function ShituList()
      {
         super();
         this._type = API.dataCenter.stats.level < LIMIT_LEVEL ? TYPE_PRENTICE : TYPE_TEACHER;
         this.init();
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         API.client.Tutor_requestLeaveTutor();
      }
      
      private function setBtnEnabled() : void
      {
         if(this._type == TYPE_PRENTICE)
         {
            this._cancelBtn.enabled = this._btn.enabled = ShituListManage.getIntance().shituData.length > 0 ? true : false;
         }
         else
         {
            this._btn.enabled = ShituListManage.getIntance().shituData.length > 0 ? true : false;
         }
      }
      
      private function onClickBtn(param1:MouseEvent) : void
      {
         if(this._type == TYPE_PRENTICE)
         {
            API.client.Tutor_requestFetchItem();
         }
         else if(this._type == TYPE_TEACHER)
         {
            API.client.Tutor_requestGiveItem();
         }
      }
      
      private function init() : void
      {
         this._listGird = new FriendGird(this._type);
         addChild(this._listGird);
         this._label = BaseUtil.getLabel("",UIConfig.UI_ORANGE);
         this._label.width = width;
         this._label.height = 18;
         this._label.x = 2;
         this._label.y = height + 4;
         addChild(this._label);
         if(this._type == TYPE_PRENTICE)
         {
            this._label.text = LangUtil.get("SHITU_WINDOW_LABEL_1");
         }
         else if(this._type == TYPE_TEACHER)
         {
            this._label.text = LangUtil.get("SHITU_WINDOW_LABEL_2");
         }
         this._btn = new MButtonF();
         this._btn.isScale9Grid = false;
         this._btn.width = UIConfig.btn_width_two;
         this._btn.addEventListener(MouseEvent.CLICK,this.onClickBtn,false,0,true);
         if(this._type == TYPE_PRENTICE)
         {
            this._btn.text = LangUtil.get("AWARD_BTN");
         }
         else if(this._type == TYPE_TEACHER)
         {
            this._btn.text = LangUtil.get("SHITU_WINDOW_FAFANG");
         }
         this._btn.x = width - this._btn.width - 4;
         this._btn.y = this._label.y;
         addChild(this._btn);
         this._okBtn = new MButtonF();
         this._okBtn.isScale9Grid = false;
         this._okBtn.width = UIConfig.btn_width_four;
         this._okBtn.addEventListener(MouseEvent.CLICK,this.onClickokBtn,false,0,true);
         if(this._type == TYPE_PRENTICE)
         {
            this._okBtn.text = LangUtil.get("WOYAO_BAISHI");
         }
         else if(this._type == TYPE_TEACHER)
         {
            this._okBtn.text = LangUtil.get("WOYAO_SHOUTU");
         }
         addChild(this._okBtn);
         if(this._type == TYPE_PRENTICE)
         {
            this._cancelBtn = new MButtonF();
            this._cancelBtn.isScale9Grid = false;
            this._cancelBtn.width = UIConfig.btn_width_four;
            this._cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn,false,0,true);
            this._cancelBtn.text = LangUtil.get("SHITU_WINDOW_TUICHUSHIMEN");
            addChild(this._cancelBtn);
         }
         this.dolayout();
      }
      
      private function onClickokBtn(param1:MouseEvent) : void
      {
         if(this._type == TYPE_PRENTICE)
         {
            API.client.Tutor_requestQueryTutors();
         }
         else if(this._type == TYPE_TEACHER)
         {
            API.client.Tutor_requestQueryStudents();
         }
      }
      
      public function update() : void
      {
         this._listGird.setData(ShituListManage.getIntance().shituData);
         this.setBtnEnabled();
      }
      
      private function dolayout() : void
      {
         if(this._type == TYPE_PRENTICE)
         {
            this._okBtn.x = (width - this._okBtn.width * 2) / 3;
            this._okBtn.y = this._btn.y + this._btn.height + 7;
            this._cancelBtn.x = this._okBtn.x + this._okBtn.width + (width - this._okBtn.width * 2) / 3;
            this._cancelBtn.y = this._okBtn.y;
         }
         else
         {
            this._okBtn.x = (width - this._okBtn.width) / 2;
            this._okBtn.y = this._btn.y + this._btn.height + 7;
         }
      }
   }
}

