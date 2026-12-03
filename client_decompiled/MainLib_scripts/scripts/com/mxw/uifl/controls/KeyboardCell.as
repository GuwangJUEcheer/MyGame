package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.tools.PicTool;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.controls.tips.MToolTipSkill;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.KeyUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.utils.setTimeout;
   
   public class KeyboardCell extends MCell
   {
      
      public static const KEYBOARD_FRAME:int = 0;
      
      public static const SHORTCUT_COLUMN:int = 1;
      
      public static const SHORTCUT_COLUMN_PET:int = 2;
      
      public var cellBg:Sprite;
      
      private var _baseData:Object;
      
      private var _type:int;
      
      private var gridAnimation:EquipAnimationF;
      
      private var lockedIcon:Sprite;
      
      private var tipData:Object;
      
      public var keyTextField:MLabel;
      
      public var countTextField:TextField;
      
      public function KeyboardCell()
      {
         super();
         this.keyTextField = BaseUtil.getLabel("",16777215);
         this.setKeyTextFormat();
         addChild(this.keyTextField);
         with(this.keyTextField)
         {
            fontSize = 11;
            x = 2;
            y = 1;
            mouseEnabled = false;
         }
         this.countTextField.mouseWheelEnabled = false;
         this.countTextField.mouseEnabled = false;
         this.countTextField.visible = false;
      }
      
      private function setKeyTextFormat(param1:Boolean = true) : void
      {
         this.keyTextField.bold = param1;
      }
      
      public function getIconCopy() : MovieClip
      {
         if(icon)
         {
            return BaseUtil.getMCCopy(icon);
         }
         return null;
      }
      
      private function addIcon(param1:MovieClip) : void
      {
         if(param1 != null && param1.width > 0)
         {
            param1.x = this.cellBg.width - param1.width >> 1;
            param1.y = this.cellBg.height - param1.height >> 1;
            if(value.type == KeyDef.KEY_TYPE_SKILL || value.type == KeyDef.KEY_TYPE_PET_SKILL)
            {
               param1.x = this.cellBg.width - 34 >> 1;
               param1.y = this.cellBg.height - 34 >> 1;
            }
            this.cellBg.addChild(param1);
         }
      }
      
      public function init(param1:Object, param2:int = 0) : void
      {
         this._baseData = param1;
         this._type = param2;
         var _loc3_:uint = 16720418;
         if(param2 == KEYBOARD_FRAME)
         {
            this.cellBg.width = param1.width;
         }
         else
         {
            _loc3_ = 16708477;
         }
         if(param2 == SHORTCUT_COLUMN_PET)
         {
            this.keyTextField.text = "Ctrl+" + param1.name;
            this.keyTextField.x = 0;
            this.setKeyTextFormat(false);
         }
         else
         {
            this.keyTextField.text = param1.name;
         }
         this.keyTextField.color = param1.canSet ? _loc3_ : 13816530;
      }
      
      override public function removeData() : void
      {
         removeEventListener(MouseEvent.ROLL_OVER,this.updateItemToolTip);
         if(icon != null && icon.parent == this.cellBg)
         {
            this.cellBg.removeChild(icon);
         }
         icon = null;
         value = null;
         this.tipData = null;
         this.removeToolTip();
         if(this.countTextField != null)
         {
            this.countTextField.text = "";
            this.countTextField.visible = false;
         }
         if(Boolean(this.lockedIcon) && contains(this.lockedIcon))
         {
            removeChild(this.lockedIcon);
            this.lockedIcon = null;
         }
         removeCoolDown();
         this.removeDefaultSkill();
      }
      
      private function updateItemToolTip(param1:MouseEvent = null) : void
      {
         this.removeToolTip();
         if(value)
         {
            this.tipData = ItemFactory.createSingleItem(value.action);
            itemTooltip = MToolTipItem.createToolTip(PopUpMananger.stage,this,this.tipData);
         }
      }
      
      public function get baseData() : Object
      {
         return this._baseData;
      }
      
      public function setDefaultSkill() : void
      {
         var _loc2_:int = 0;
         this.removeDefaultSkill();
         var _loc1_:int = this._baseData.width == 40 ? 3 : this._baseData.width - 34 >> 1;
         _loc2_ = 3;
         this.gridAnimation = new EquipAnimationF();
         this.gridAnimation.mouseChildren = this.gridAnimation.mouseEnabled = false;
         this.gridAnimation.x = _loc1_;
         this.gridAnimation.y = _loc2_;
         addChild(this.gridAnimation);
      }
      
      override public function setCellValue(param1:*) : void
      {
         var keyObj:Object = null;
         var setItemCellData:Function = null;
         var skill:SkillInfo = null;
         var shortcutKeyName:String = null;
         var keyData:* = param1;
         setItemCellData = function():void
         {
            icon = PicTool.getItemPic(keyData.action);
            var _loc1_:int = int(API.dataCenter.isBagExistItem(keyData.action));
            if(_loc1_ == 0)
            {
               removeData();
               return;
            }
            setItemCount(_loc1_);
            addEventListener(MouseEvent.ROLL_OVER,updateItemToolTip,false,0,true);
            addIcon(icon);
         };
         this.removeData();
         if(keyData == null)
         {
            return;
         }
         keyObj = {
            "type":keyData.type,
            "action":keyData.action,
            "keyId":this.baseData.keyId
         };
         value = keyObj;
         switch(keyData.type)
         {
            case KeyDef.KEY_TYPE_CONSUME:
               if(API.dataCenter.commonItems.length > 0)
               {
                  setItemCellData();
               }
               else
               {
                  setTimeout(setItemCellData,4000);
               }
               break;
            case KeyDef.KEY_TYPE_SKILL:
               icon = PicTool.getSkillPic(keyObj.action);
               skill = API.dataCenter.getSkillInfo(keyObj.action);
               if(skill)
               {
                  this.tipData = API.dataCenter.createSkillObject(skill);
                  if(keyObj.action != 0)
                  {
                     this.setItemCount(this.tipData.floor);
                  }
                  else
                  {
                     this.countTextField.text = "";
                  }
                  itemTooltip = MToolTipSkill.createToolTip(PopUpMananger.stage,this,this.tipData,MToolTipSkill.SKILL_TYPE_PLAYER);
               }
               if(keyData.action == API.targetHandler.defaultSkill)
               {
                  this.setDefaultSkill();
               }
               this.addIcon(icon);
               break;
            case KeyDef.KEY_TYPE_PET_SKILL:
               icon = PicTool.getPetSkillPic(keyData.action);
               this.tipData = API.dataCenter.createPetSkillObject(keyData.action,1);
               this.setItemCount(this.tipData.floor);
               this.countTextField.visible = false;
               itemTooltip = MToolTipSkill.createToolTip(PopUpMananger.stage,this,this.tipData,MToolTipSkill.SKILL_TYPE_PET);
               this.addIcon(icon);
               break;
            default:
               icon = new KeyboardShortcurIconF();
               shortcutKeyName = KeyUtil.getShortcutKeyName(keyData.action);
               if(shortcutKeyName == "")
               {
                  this.removeData();
                  return;
               }
               KeyboardShortcurIcon(icon).text = shortcutKeyName;
               this.countTextField.visible = false;
               this.countTextField.text = "";
               this.addIcon(icon);
         }
      }
      
      public function setItemCount(param1:int) : void
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         if(Boolean(this.countTextField) && param1 > 0)
         {
            _loc2_ = param1 + "";
            if(value.type == KeyDef.KEY_TYPE_SKILL)
            {
               _loc3_ = int(API.dataCenter.getAddedSkillLevel(value.action));
               if(_loc3_ > 0)
               {
                  _loc2_ += "+" + _loc3_;
               }
            }
            this.countTextField.text = _loc2_;
            if(icon)
            {
               this.countTextField.x = (this.cellBg.width - icon.width >> 1) + 3;
            }
            this.countTextField.visible = true;
         }
         else if(value.type != KeyDef.KEY_TYPE_SKILL)
         {
            this.removeData();
         }
      }
      
      public function removeDefaultSkill() : void
      {
         if(this.gridAnimation)
         {
            removeChild(this.gridAnimation);
            this.gridAnimation = null;
         }
      }
      
      private function removeToolTip() : void
      {
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
   }
}

