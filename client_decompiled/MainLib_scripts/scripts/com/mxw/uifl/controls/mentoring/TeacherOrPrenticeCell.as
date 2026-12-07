package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.API;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class TeacherOrPrenticeCell extends Sprite implements ICellRenderer
   {
      
      private var _lookBtn:MButton3;
      
      private var _listData:ListData;
      
      private var _data:Object;
      
      private var _tf:TextField;
      
      protected var _icon:PortraitHead;
      
      private var _charHeadBg:Sprite;
      
      private var _selectedBg:Sprite;
      
      private var _selected:Boolean;
      
      public function TeacherOrPrenticeCell()
      {
         super();
         this.init();
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      private function init() : void
      {
         this._charHeadBg = new MGrid_background();
         this._charHeadBg.x = 4;
         this._charHeadBg.width = this._charHeadBg.height = 54;
         addChild(this._charHeadBg);
         this._selectedBg = new MSelected_background1();
         this._selectedBg.width = 312;
         this._selectedBg.height = 56;
         this._selectedBg.x = 2;
         this._selectedBg.y = 1;
         this._selectedBg.visible = false;
         addChild(this._selectedBg);
         this._tf = new TextField();
         this._tf.mouseEnabled = this._tf.selectable = false;
         this._tf.wordWrap = this._tf.multiline = true;
         this._tf.textColor = UIConfig.UI_ORANGE;
         this._tf.filters = BaseUtil.getGlowFilter();
         this._tf.width = 208;
         this._tf.x = this._charHeadBg.x + this._charHeadBg.width + 4;
         this._tf.htmlText = "";
         this._tf.height = this._tf.textHeight + 5;
         this._tf.y = this._charHeadBg.y + (this._charHeadBg.height - this._tf.textHeight) / 2;
         addChild(this._tf);
         this._lookBtn = new MButtonF();
         this._lookBtn.isScale9Grid = false;
         this._lookBtn.width = UIConfig.btn_width_two;
         this._lookBtn.x = this._tf.width + this._tf.x + 2;
         this._lookBtn.y = this._charHeadBg.y + (this._charHeadBg.height - this._lookBtn.height) / 2;
         this._lookBtn.text = LangUtil.get("MAIL_EXAMINE");
         addChild(this._lookBtn);
         this._lookBtn.addEventListener(MouseEvent.CLICK,this.onClickLookBtn,false,0,true);
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler,false,0,true);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler,false,0,true);
      }
      
      private function onClickLookBtn(param1:MouseEvent) : void
      {
         API.ui.clickCharacter(this._data.charId);
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this._selectedBg.visible = true;
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1;
         if(param1)
         {
            if(this._icon)
            {
               this._charHeadBg.removeChild(this._icon);
               this._icon = null;
            }
            if(this._data.face > 0)
            {
               this._icon = new PortraitHead(true,54,54,PortraitHead.TYPE_CHAR);
               this._icon.skin = this._data.face;
               this._icon.x = this._charHeadBg.width / 2;
               this._icon.y = this._charHeadBg.height / 2;
               this._charHeadBg.addChild(this._icon);
            }
            this._tf.htmlText = param1.name + "<br>" + this._data.level.toString() + JobTool.getJobString(this._data.job);
            this._tf.height = this._tf.textHeight + 5;
            this._tf.y = this._charHeadBg.y + (this._charHeadBg.height - this._tf.textHeight) / 2;
         }
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         if(!this._selected)
         {
            this._selectedBg.visible = false;
         }
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
            this._selectedBg.visible = this._selected;
         }
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
   }
}

