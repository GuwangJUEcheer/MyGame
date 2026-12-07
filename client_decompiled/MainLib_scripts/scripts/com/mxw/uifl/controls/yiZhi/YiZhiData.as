package com.mxw.uifl.controls.yiZhi
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.spirit.CocoSpirit;
   import com.mxw.data.spirit.SpiritColor;
   
   public class YiZhiData
   {
      
      public var attrValue:int;
      
      public var detailDesc:String;
      
      public var reqLevel:int;
      
      public var iconInfo:Object;
      
      public var price:int;
      
      public var name:String;
      
      public var desc:String;
      
      public var attrType:String;
      
      public var level:int = 1;
      
      public var id:int = 0;
      
      public var speed:int;
      
      public var color:int = -1;
      
      public var exp:int = 0;
      
      private var _datData:Object;
      
      public var textColor:uint;
      
      public var colorType:String;
      
      public var slot:int = 0;
      
      public function YiZhiData(param1:CocoSpirit = null)
      {
         super();
         if(param1)
         {
            this.id = param1.id;
            this.exp = param1.exp;
            this.color = param1.color;
            this.slot = param1.slot;
            this.level = param1.level;
            this.initData(this.id);
         }
      }
      
      public static function getYiZhiData(param1:int) : YiZhiData
      {
         var _loc2_:YiZhiData = new YiZhiData();
         _loc2_.initData(param1);
         return _loc2_;
      }
      
      public function getAttrValue(param1:int) : int
      {
         var _loc2_:int = 0;
         var _loc3_:int = 1;
         if(this.id == 801 || this.id == 802)
         {
            return 3 * Math.max(1,Math.min(20,param1));
         }
         if(this.id == 601 || this.id == 602)
         {
            return 1200;
         }
         if(this._datData)
         {
            while(_loc3_ <= param1)
            {
               _loc2_ = Math.max(_loc2_,int(ObjectAccessor.getFromObject(this._datData,["spec","attrValues","level" + _loc3_])));
               _loc3_++;
            }
         }
         return _loc2_;
      }
      
      public function get rongHeExp() : int
      {
         if(this.color == SpiritColor.YELLOW)
         {
            return 1200;
         }
         var _loc1_:Object = ImgUtil.getImg(ImgType.Spirit,"common");
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,["levelUp","level" + 1]);
         return _loc2_[this.colorType] + this.exp;
      }
      
      public function get introduceDesc() : String
      {
         var _loc1_:int = this.getAttrValue(2) - this.getAttrValue(1);
         var _loc2_:RegExp = /#value#/g;
         var _loc3_:String = StringTool.getYiZhiString(this.id,"desc");
         if(_loc3_)
         {
            return _loc3_.replace(_loc2_,_loc1_);
         }
         return "";
      }
      
      public function get hasColorName() : String
      {
         return "<font color=\'#" + this.textColor.toString(16) + "\'>" + this.name + "</font>";
      }
      
      private function initData(param1:int) : void
      {
         this.id = param1;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Spirit,"items");
         this._datData = ObjectAccessor.getFromObject(_loc2_,[param1]);
         if(this._datData)
         {
            this.price = this._datData.info.price;
            this.reqLevel = this._datData.info.reqLevel;
            this.colorType = this._datData.spec.color;
            this.iconInfo = this._datData.info.icon.value;
            if(this.color == -1)
            {
               this.setColor(this.colorType);
            }
            if(this.color != SpiritColor.GRAY)
            {
               this.attrType = this._datData.spec.attrType;
               this.attrValue = this.getAttrValue(this.level);
            }
            this.setTextColor();
         }
         this.name = StringTool.getYiZhiString(param1);
         this.desc = this.getYiZhiDesc();
         this.detailDesc = this.getYiZhiDetailDesc();
      }
      
      private function getYiZhiDesc() : String
      {
         var _loc1_:RegExp = /#value#/g;
         var _loc2_:String = StringTool.getYiZhiString(this.id,"desc");
         if(_loc2_)
         {
            return _loc2_.replace(_loc1_,this.attrValue);
         }
         return "";
      }
      
      public function get maxExp() : int
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Spirit,"common");
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,["levelUp","level" + (this.level + 1)]);
         if(!_loc2_)
         {
            _loc2_ = ObjectAccessor.getFromObject(_loc1_,["levelUp","level" + this.level]);
         }
         return _loc2_[this.colorType];
      }
      
      public function get datData() : Object
      {
         return this._datData;
      }
      
      private function setColor(param1:String) : void
      {
         switch(param1)
         {
            case "gray":
               this.color = SpiritColor.GRAY;
               break;
            case "green":
               this.color = SpiritColor.GREEN;
               break;
            case "blue":
               this.color = SpiritColor.BLUE;
               break;
            case "pink":
               this.color = SpiritColor.PINK;
               break;
            case "pueple":
               this.color = SpiritColor.PUEPLE;
               break;
            case "yellow":
               this.color = SpiritColor.YELLOW;
               break;
            case "red":
               this.color = SpiritColor.RED;
               break;
            case "lpink":
               this.color = SpiritColor.LPINK;
         }
      }
      
      private function setTextColor() : void
      {
         switch(this.color)
         {
            case SpiritColor.GRAY:
               this.textColor = 10066329;
               this.speed = 0;
               break;
            case SpiritColor.BLUE:
               this.textColor = UIConfig.UI_BLUE;
               this.speed = 3;
               break;
            case SpiritColor.GREEN:
               this.textColor = UIConfig.UI_GREEN;
               this.speed = 1;
               break;
            case SpiritColor.PINK:
               this.textColor = UIConfig.UI_PINK;
               this.speed = 5;
               break;
            case SpiritColor.YELLOW:
               this.textColor = UIConfig.UI_YELLOW;
               this.speed = 3;
               break;
            case SpiritColor.PUEPLE:
               this.textColor = UIConfig.UI_ZHI_SE;
               this.speed = 5;
               break;
            case SpiritColor.RED:
               this.textColor = UIConfig.UI_RED;
               this.speed = 7;
               break;
            case SpiritColor.LPINK:
               this.textColor = 16766720;
               this.speed = 7;
         }
      }
      
      private function getYiZhiDetailDesc() : String
      {
         var _loc1_:String = StringTool.getYiZhiString(this.id,"detailDesc");
         if(_loc1_ == null)
         {
            _loc1_ = "";
         }
         return _loc1_;
      }
   }
}

