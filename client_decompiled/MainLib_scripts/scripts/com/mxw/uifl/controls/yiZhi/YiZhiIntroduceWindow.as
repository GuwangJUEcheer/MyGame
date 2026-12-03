package com.mxw.uifl.controls.yiZhi
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.spirit.SpiritColor;
   import com.mxw.uifl.base.controls.UIWindow;
   import fl.controls.List;
   import fl.data.DataProvider;
   
   public class YiZhiIntroduceWindow extends UIWindow
   {
      
      private var _list:List;
      
      public function YiZhiIntroduceWindow()
      {
         super(455,430,false);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("YIZHI_INTRODUCE_LABEL");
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
         this._list.setStyle("cellRenderer",YiZhiItemRenderer);
         this.drawList();
      }
      
      private function drawList() : void
      {
         var _loc3_:String = null;
         var _loc4_:YiZhiData = null;
         var _loc5_:String = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Spirit,"items");
         var _loc2_:Array = new Array();
         for(_loc3_ in _loc1_)
         {
            _loc4_ = YiZhiData.getYiZhiData(int(_loc3_));
            if(_loc4_.color != SpiritColor.GRAY)
            {
               if(_loc4_.color == SpiritColor.YELLOW)
               {
                  _loc5_ = CN.replaceString(LangUtil.get("YIZHI_DETALI_YELLOW_TEXT"),_loc4_.textColor.toString(16),_loc4_.name,_loc4_.introduceDesc);
               }
               else
               {
                  _loc5_ = CN.replaceString(LangUtil.get("YIZHI_DETALI_TEXT"),_loc4_.textColor.toString(16),_loc4_.name,_loc4_.introduceDesc);
               }
               _loc2_.push({
                  "text":_loc5_,
                  "color":_loc4_.color
               });
            }
         }
         _loc2_.sortOn("color",Array.NUMERIC | Array.DESCENDING);
         this._list.dataProvider = new DataProvider(_loc2_);
      }
   }
}

import com.mxw.uifl.base.controls.MLabel;
import fl.controls.listClasses.ICellRenderer;
import fl.controls.listClasses.ListData;
import flash.display.DisplayObject;
import flash.display.Sprite;

class YiZhiItemRenderer extends Sprite implements ICellRenderer
{
   
   private var _listData:ListData;
   
   private var _data:Object;
   
   private var _line:DisplayObject;
   
   private var _label:MLabel;
   
   private var _selected:Boolean;
   
   public function YiZhiItemRenderer()
   {
      super();
      this._label = new MLabel();
      this._label.adjustContent = false;
      this._label.width = 406;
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
      this._label.htmlText = this._data.text;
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
