package com.mxw.uifl.controls.effort
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class EffortWindowCell extends Sprite implements ICellRenderer
   {
      
      private var _data:*;
      
      private var award_desigantion:MLabel;
      
      public var selectedFrame:Sprite;
      
      private var effor_aim:MLabel;
      
      private var itemIcon:Sprite;
      
      private var efforTitle:MLabel;
      
      private var background:Sprite;
      
      private var titleBg:Sprite;
      
      private var _listData:ListData;
      
      private var green_bar:MBar;
      
      private var red_bar:MBar;
      
      private var effor_award:MLabel;
      
      private var effor_pointCount:MLabel;
      
      private var _selected:Boolean;
      
      public function EffortWindowCell()
      {
         super();
         this.createItem();
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      private function setTextFieldColor(param1:uint = 2003199) : void
      {
         this.efforTitle.color = this.effor_aim.color = this.effor_pointCount.color = this.award_desigantion.color = this.effor_award.color = param1;
      }
      
      private function __onMouseOver(param1:MouseEvent) : void
      {
         addEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut,false,0,true);
         this.selectedFrame.visible = true;
      }
      
      public function setBarData() : void
      {
         var _loc1_:Boolean = this._data.curJindu == this._data.data.condition.value;
         this.setFilters(_loc1_);
         if(_loc1_)
         {
            this.green_bar.visible = false;
            this.red_bar.visible = true;
            this.setTextFieldColor(UIConfig.UI_GREEN);
            this.red_bar.setData(this._data.curJindu,this._data.data.condition.value);
         }
         else
         {
            this.setTextFieldColor(UIConfig.UI_BLUE);
            this.red_bar.visible = false;
            this.green_bar.visible = true;
            this.green_bar.setData(this._data.curJindu,this._data.data.condition.value);
         }
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int, param6:Boolean = false) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         param1.color = UIConfig.UI_BLUE;
         param1.mouseEnabled = param6;
         addChild(param1);
      }
      
      public function getCellData() : *
      {
         return this.data;
      }
      
      public function destroy() : void
      {
         while(this.itemIcon.numChildren > 1)
         {
            this.itemIcon.removeChildAt(this.itemIcon.numChildren - 1);
         }
         this.efforTitle.text = "";
         this.effor_aim.text = "";
         this.effor_pointCount.text = "";
         this.effor_award.text = "";
         this.award_desigantion.text = "";
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setTextFieldX(param1:int, param2:int) : void
      {
         this.setTextFieldXYWH(this.award_desigantion,param1,55,param2,20);
      }
      
      private function createItem() : void
      {
         this.background = new MPane_background();
         this.background.width = 420;
         this.background.height = 100;
         addChild(this.background);
         this.titleBg = new ListSeparator_background2();
         this.titleBg.x = 2;
         this.titleBg.y = 4;
         this.titleBg.width = 414;
         this.titleBg.height = 28;
         addChild(this.titleBg);
         this.selectedFrame = new MSelected_background1();
         this.selectedFrame.width = 420;
         this.selectedFrame.height = 100;
         this.selectedFrame.visible = false;
         addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOver,false,0,true);
         addChild(this.selectedFrame);
         this.itemIcon = new MGrid_background();
         this.itemIcon.width = this.itemIcon.height = 50;
         this.itemIcon.x = 9;
         this.itemIcon.y = 38;
         addChild(this.itemIcon);
         this.green_bar = new MBarExpF();
         this.green_bar.width = 103;
         this.green_bar.label.text = "";
         this.green_bar.setBarStartXToZero();
         this.green_bar.x = 272;
         this.green_bar.y = 10;
         addChild(this.green_bar);
         this.red_bar = new MBarHPF();
         this.red_bar.width = 103;
         this.red_bar.label.text = "";
         this.red_bar.setBarStartXToZero();
         this.red_bar.x = 272;
         this.red_bar.y = 10;
         this.red_bar.visible = false;
         addChild(this.red_bar);
         this.efforTitle = BaseUtil.getLabel("");
         this.setTextFieldXYWH(this.efforTitle,60,10,211,20);
         this.effor_aim = BaseUtil.getLabel("");
         this.setTextFieldXYWH(this.effor_aim,65,37,350,20);
         this.effor_pointCount = BaseUtil.getLabel("");
         this.setTextFieldXYWH(this.effor_pointCount,65,55,114,20);
         this.award_desigantion = BaseUtil.getLabel("");
         this.setTextFieldXYWH(this.award_desigantion,180,55,235,20);
         this.effor_award = BaseUtil.getLabel("");
         this.setTextFieldXYWH(this.effor_award,65,73,350,20);
      }
      
      public function set selected(param1:Boolean) : void
      {
         if(this._selected != param1)
         {
            this._selected = param1;
         }
      }
      
      public function setFilters(param1:Boolean) : void
      {
         if(param1)
         {
            Sprite(this.itemIcon).filters = null;
         }
         else
         {
            Sprite(this.itemIcon).filters = Style.getDisableFilter();
         }
      }
      
      private function __onMouseOut(param1:MouseEvent) : void
      {
         removeEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut);
         this.selectedFrame.visible = false;
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      public function set data(param1:Object) : void
      {
         var _loc2_:Sprite = null;
         var _loc3_:String = null;
         var _loc4_:Object = null;
         var _loc5_:String = null;
         this.destroy();
         if(param1)
         {
            this._data = param1;
            _loc2_ = PicTool.getChengJIuPicFromNodeData(param1.data);
            _loc2_.x = this.itemIcon.width - _loc2_.width >> 1;
            _loc2_.y = this.itemIcon.height - _loc2_.height >> 1;
            this.itemIcon.addChild(_loc2_);
            this.efforTitle.htmlText = param1.data.name;
            this.effor_aim.htmlText = CN.EFFOR_WINDOW_CELL_AIM + param1.data.desc;
            this.effor_pointCount.htmlText = CN.EFFOR_WINDOW_POINT_COUNT + param1.data.point;
            this.award_desigantion.htmlText = CN.EFFOR_WINDOW_AWARD_DESIGANTION + param1.data.title;
            _loc3_ = "";
            for each(_loc4_ in param1.data.encourage)
            {
               _loc5_ = StringTool.getItemString(_loc4_.itemid);
               if(_loc3_)
               {
                  if(_loc5_)
                  {
                     _loc3_ = _loc3_ + "【" + CN.EFFOR_WINDOW_AWARD_ITEM + _loc5_ + "】,";
                  }
               }
               else if(_loc5_)
               {
                  _loc3_ = "【" + CN.EFFOR_WINDOW_AWARD_ITEM + _loc5_ + "】,";
               }
            }
            if(param1.data.point > 0)
            {
               _loc3_ += CN.EFFOR_WINDOW_DIANJUAN + param1.data.point + CN.EFFOR_WINDOW_MAX_HP + param1.data.point;
            }
            this.effor_award.htmlText = CN.EFFOR_WINDOW_AWARD_TESHU + _loc3_;
            this.setBarData();
         }
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
      
      public function removeEvent() : void
      {
         this.selectedFrame.visible = false;
         removeEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOver);
         removeEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut);
      }
   }
}

