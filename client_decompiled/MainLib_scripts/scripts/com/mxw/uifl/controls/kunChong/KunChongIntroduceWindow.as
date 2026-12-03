package com.mxw.uifl.controls.kunChong
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.UIWindow;
   import fl.controls.List;
   import fl.data.DataProvider;
   
   public class KunChongIntroduceWindow extends UIWindow
   {
      
      private var _list:List;
      
      public function KunChongIntroduceWindow()
      {
         super(265,217,false);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("KUNCHONG_INTRODUCE");
         _contentBg = new MYellow_background();
         _contentBg.y = 38;
         _contentBg.x = UIConfig.CONTENT_GAP;
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - UIConfig.CONTENT_GAP - _contentBg.y;
         addChild(_contentBg);
         this._list = new List();
         this._list.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._list.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._list.width = _contentBg.width - UIConfig.BORDER_GAP * 2 - 2;
         this._list.height = _contentBg.height - UIConfig.BORDER_GAP * 2 - 2;
         addChild(this._list);
         this._list.rowHeight = 26;
         this._list.setStyle("cellRenderer",KunChongInroduceItemRenderer);
         this.drawList();
      }
      
      private function drawList() : void
      {
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,["KunChong","attr"]);
         if(!_loc1_)
         {
            return;
         }
         var _loc2_:Array = new Array();
         for(_loc3_ in _loc1_)
         {
            _loc4_ = this.parseKunChongAttribute(_loc1_[_loc3_]["attribute"],int(_loc3_));
            _loc2_ = _loc2_.concat(_loc4_);
         }
         this._list.dataProvider = new DataProvider(_loc2_);
      }
      
      private function parseKunChongAttribute(param1:String, param2:int) : Array
      {
         if(!param1)
         {
            return null;
         }
         var _loc3_:Array = new Array();
         var _loc4_:Array = param1.split(":");
         var _loc5_:String = _loc4_[0];
         var _loc6_:Object = {
            "id":param2,
            "type":_loc5_
         };
         _loc3_.push(_loc6_);
         return _loc3_;
      }
   }
}

import com.mxw.common.data.items.ItemFactory;
import com.mxw.common.gameCommon.language.CN;
import com.mxw.common.tools.LangUtil;
import com.mxw.common.tools.StringTool;
import com.mxw.uifl.base.controls.MGlowLabel;
import com.mxw.uifl.base.controls.MLabel;
import fl.controls.listClasses.ICellRenderer;
import fl.controls.listClasses.ListData;
import flash.display.DisplayObject;
import flash.display.Sprite;

class KunChongInroduceItemRenderer extends Sprite implements ICellRenderer
{
   
   private var _listData:ListData;
   
   private var _data:Object;
   
   private var _line:DisplayObject;
   
   private var _label:MLabel;
   
   private var _selected:Boolean;
   
   public function KunChongInroduceItemRenderer()
   {
      super();
      this._label = new MGlowLabel();
      this._label.adjustContent = false;
      this._label.width = 236;
      addChild(this._label);
      this._line = new LineHPicF();
      this._line.y = 22;
      this._line.width = this._label.width;
      addChild(this._line);
   }
   
   public function setSize(param1:Number, param2:Number) : void
   {
   }
   
   private function draw() : void
   {
      var _loc1_:String = StringTool.getItemString(this._data.id);
      var _loc2_:String = ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPE_EN_NAMES.indexOf(this._data.type)];
      this._label.text = CN.replaceString(LangUtil.get("KUNCHONG_INTRODUCE_DESC"),_loc1_,_loc2_);
   }
   
   public function set listData(param1:ListData) : void
   {
      this._listData = param1;
   }
   
   public function get selected() : Boolean
   {
      return this._selected;
   }
   
   public function set data(param1:Object) : void
   {
      this._data = param1;
      if(this._data)
      {
         this.draw();
      }
   }
   
   public function get listData() : ListData
   {
      return this._listData;
   }
   
   public function setMouseState(param1:String) : void
   {
   }
   
   public function get data() : Object
   {
      return this._data;
   }
   
   public function set selected(param1:Boolean) : void
   {
      this._selected = param1;
   }
}
