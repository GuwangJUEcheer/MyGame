package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class CommendTeacherOrPrentice extends UIWindow
   {
      
      public static const TYPE_TEACHER:int = 1;
      
      public static const TYPE_PRENTICE:int = 2;
      
      private var cancelBtn:MButton3;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var _selectCharId:int;
      
      private var _tf:TextField;
      
      private var boxTf:Box;
      
      private var okBtn:MButton3;
      
      private var _tpye:int;
      
      private var data:Object;
      
      private var _list:List;
      
      public function CommendTeacherOrPrentice()
      {
         super(358,395);
      }
      
      public function init(param1:int) : void
      {
         this._tpye = param1;
         this.newBackground();
         if(this._tpye == TYPE_TEACHER)
         {
            title = LangUtil.get("COMMEND_TEACHER_WINDOW_TITLE");
         }
         else
         {
            title = LangUtil.get("COMMEND_TEACHER_WINDOW_TITLE_2");
         }
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.align = TextFormatAlign.LEFT;
         this._tf = new TextField();
         this._tf.wordWrap = this._tf.multiline = true;
         this._tf.mouseEnabled = this._tf.selectable = false;
         this._tf.textColor = UIConfig.UI_WHITE;
         this._tf.setTextFormat(_loc2_);
         this._tf.defaultTextFormat = _loc2_;
         this._tf.filters = BaseUtil.getGlowFilter();
         addChild(this._tf);
         this._list = new List();
         this._list.horizontalScrollPolicy = ScrollPolicy.OFF;
         this._list.verticalScrollPolicy = ScrollPolicy.ON;
         this._list.verticalScrollPosition = 0;
         this._list.setStyle("cellRenderer",TeacherOrPrenticeCell);
         this._list.rowHeight = 56;
         this._list.addEventListener(ListEvent.ITEM_CLICK,this.onClickList,false,0,true);
         addChild(this._list);
         this.okBtn = new MButtonF();
         this.okBtn.isScale9Grid = false;
         this.okBtn.width = UIConfig.btn_width_two;
         if(this._tpye == TYPE_TEACHER)
         {
            this.okBtn.text = LangUtil.get("BAISHI_TEXT");
         }
         else
         {
            this.okBtn.text = LangUtil.get("SHOUTU_TEXT");
         }
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.isScale9Grid = false;
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = LangUtil.get("COMMON_CANCEL");
         addChild(this.cancelBtn);
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onClickOkBtn,false,0,true);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCalcellBtn,false,0,true);
         this.doLayout();
      }
      
      private function doLayout() : void
      {
         this.background2.x = 6;
         this.background2.y = 39;
         this.background2.width = background.width - 12;
         this.background3.x = 11;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 172;
         this._tf.width = this.background2.width - 8;
         this._tf.x = this.background2.x + 5;
         this._tf.y = this.background2.y + 5;
         this._tf.height = this._tf.textHeight + 5;
         this.background3.y = this._tf.y + this._tf.height + 5;
         this.background2.height = this._tf.height + this.background3.height + 15;
         this._list.width = this.background3.width - 6;
         this._list.height = this.background3.height - 4;
         this._list.x = this.background3.x;
         this._list.y = this.background3.y + 2;
         this.okBtn.x = this.background3.x + (this.background3.width - 2 * this.okBtn.width) / 3;
         this.okBtn.y = this.background2.y + this.background2.height + 5;
         this.cancelBtn.x = this.okBtn.x + this.okBtn.width + (this.background3.width - 2 * this.okBtn.width) / 3;
         this.cancelBtn.y = this.okBtn.y;
         background.height = this.okBtn.y + this.okBtn.height + 5;
      }
      
      private function onClickCalcellBtn(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:DataProvider = null;
         if(this._tpye == TYPE_TEACHER)
         {
            _loc2_ = new DataProvider(param1["tutors"]);
            if(param1.hasOwnProperty("online") && param1.online == 1)
            {
               this._tf.htmlText = LangUtil.get("COMMEND_TEACHER_WINDOW_NOTICE_1");
            }
            else
            {
               this._tf.htmlText = LangUtil.get("COMMEND_TEACHER_WINDOW_NOTICE_2");
            }
         }
         else if(this._tpye == TYPE_PRENTICE)
         {
            _loc2_ = new DataProvider(param1["students"]);
            this._tf.htmlText = CN.replaceString(LangUtil.get("COMMEND_TEACHER_WINDOW_NOTICE_3"),param1.count);
         }
         this._list.dataProvider = _loc2_;
         this._list.selectedIndex = 0;
         this._selectCharId = this._list.getItemAt(this._list.selectedIndex).charId;
         this._list.verticalScrollPosition = 0;
         this.doLayout();
      }
      
      private function newBackground() : void
      {
         this.background2 = new MYellow_background();
         addChild(this.background2);
         this.background3 = new MPane_background();
         addChild(this.background3);
      }
      
      private function onClickList(param1:ListEvent) : void
      {
         this._selectCharId = param1.item.charId;
      }
      
      private function onClickOkBtn(param1:MouseEvent) : void
      {
         if(this._tpye == TYPE_TEACHER)
         {
            API.client.Tutor_requestApplyTutor(this._selectCharId);
         }
         else
         {
            API.client.Tutor_requestApplyStudent(this._selectCharId);
         }
      }
   }
}

